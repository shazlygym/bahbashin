<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\DeliveryOrder;
use App\Models\User;
use App\Services\MediaService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Schema;
use Illuminate\Validation\ValidationException;

/**
 * CRUD عام لكل موديولات اللوحة بناءً على config/admin.php.
 */
class ModuleCrudController extends Controller
{
    public function __construct(private MediaService $media) {}

    /* ============================ القوائم ============================ */

    public function index(Request $request, string $module)
    {
        [$key, $config, $model] = $this->resolve($module);

        $query = $config['model']::query();

        if (! empty($config['with'])) {
            $query->with($config['with']);
        }

        if ($request->filled('q') && ! empty($config['search'])) {
            $term = '%'.$request->query('q').'%';
            $query->where(function ($q) use ($config, $term) {
                foreach ($config['search'] as $column) {
                    $q->orWhere($column, 'like', $term);
                }
            });
        }

        // طلبات الدليفري: الفلترة بالحالة
        if ($config['status_notify'] ?? false) {
            if ($status = $request->query('status')) {
                $query->where('status', $status);
            }
        }

        $items = $query->latest()->paginate(20)->withQueryString();

        return view('admin.modules.index', [
            'moduleKey' => $key,
            'config' => $config,
            'items' => $items,
        ]);
    }

    /* ============================ الإضافة ============================ */

    public function create(Request $request, string $module)
    {
        [$key, $config, $model] = $this->resolve($module);

        return view('admin.modules.form', [
            'moduleKey' => $key,
            'config' => $config,
            'item' => null,
            'resolvedSelects' => $this->resolveSelects($config),
        ]);
    }

    public function store(Request $request, string $module)
    {
        [$key, $config, $model] = $this->resolve($module);

        [$data, $imageFields] = $this->validated($request, $config, $model);

        $item = $model::create($data);

        foreach ($imageFields as $field => $file) {
            $item->update([$field => $this->media->storeImage($file, str_replace('-', '_', $key))]);
        }

        return redirect()
            ->route('admin.module.index', $key)
            ->with('success', "تمت إضافة عنصر جديد في {$config['label']}.");
    }

    /* ============================ التعديل ============================ */

    public function edit(Request $request, string $module, int $id)
    {
        [$key, $config, $model] = $this->resolve($module);

        $item = $model::findOrFail($id);

        return view('admin.modules.form', [
            'moduleKey' => $key,
            'config' => $config,
            'item' => $item,
            'resolvedSelects' => $this->resolveSelects($config),
        ]);
    }

    public function update(Request $request, string $module, int $id)
    {
        [$key, $config, $model] = $this->resolve($module);

        $item = $model::findOrFail($id);

        [$data, $imageFields] = $this->validated($request, $config, $model);

        $previousStatus = $item->status ?? null;
        $item->update($data);

        foreach ($imageFields as $field => $file) {
            if (! empty($item->{$field})) {
                $this->media->delete('public', $item->{$field});
            }
            $item->update([$field => $this->media->storeImage($file, str_replace('-', '_', $key))]);
        }

        // تغيير حالة طلب دليفري → إشعار لصاحب الطلب
        if (($config['status_notify'] ?? false) && isset($data['status']) && $data['status'] !== $previousStatus) {
            $item->load('user');
            if ($item->user) {
                $item->user->notify(new \App\Notifications\DeliveryOrderStatusChanged(
                    $item,
                    config('admin.delivery_statuses')[$data['status']] ?? $data['status']
                ));
            }
        }

        return redirect()
            ->route('admin.module.index', $key)
            ->with('success', 'تم حفظ التعديلات بنجاح.');
    }

    public function destroy(Request $request, string $module, int $id)
    {
        [$key, $config, $model] = $this->resolve($module);

        $item = $model::findOrFail($id);

        // حذف ملفات الصور المباشرة
        foreach ($config['fields'] as $field => $fieldConfig) {
            if (($fieldConfig['type'] ?? '') === 'image' && ! empty($item->{$field})) {
                $this->media->delete('public', $item->{$field});
            }
        }

        $item->delete();

        return back()->with('success', 'تم الحذف.');
    }

    /* ============================ Helpers ============================ */

    private function resolve(string $module): array
    {
        $config = config("admin.modules.{$module}");

        abort_unless($config, 404);

        return [$module, $config, $config['model']];
    }

    /** خيارات الـ select_model الديناميكية */
    private function resolveSelects(array $config): array
    {
        $resolved = [];

        foreach ($config['fields'] as $field => $fieldConfig) {
            if (($fieldConfig['type'] ?? '') !== 'select_model') {
                continue;
            }

            $query = $fieldConfig['model']::query();

            foreach ($fieldConfig['where'] ?? [] as $column => $value) {
                $query->where($column, $value);
            }

            $resolved[$field] = $query->orderBy('name')->get();
        }

        return $resolved;
    }

    /** تحقق الحقول وتجهيز البيانات (بوليان، صور، إلخ) */
    private function validated(Request $request, array $config, string $model): array
    {
        $rules = [];
        $booleans = [];
        $imageFields = [];

        foreach ($config['fields'] as $field => $fieldConfig) {
            $type = $fieldConfig['type'] ?? 'text';

            if ($type === 'boolean') {
                $booleans[] = $field;
                continue;
            }

            if ($type === 'image') {
                $rules[$field] = 'nullable|image|mimes:jpg,jpeg,png,webp|max:4096';
                continue;
            }

            $fieldRules = $fieldConfig['rules'] ?? 'nullable';

            $rules[$field] = $fieldRules;
        }

        $data = $request->validate($rules);

        foreach ($booleans as $field) {
            $data[$field] = $request->boolean($field);
        }

        // الصور ترفع بعد حفظ الصف الأساسي
        foreach ($config['fields'] as $field => $fieldConfig) {
            if (($fieldConfig['type'] ?? '') === 'image') {
                unset($data[$field]);
                if ($request->hasFile($field)) {
                    $imageFields[$field] = $request->file($field);
                }
            }
        }

        return [$data, $imageFields];
    }
}
