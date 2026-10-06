<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Report;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

/** الإبلاغ عن محتوى غير لائق */
class ReportController extends Controller
{
    /** الموديلات المسموح الإبلاغ عنها */
    private const REPORTABLES = [
        'ad' => \App\Models\Ad::class,
        'lost_item' => \App\Models\LostItem::class,
        'death' => \App\Models\Death::class,
        'news' => \App\Models\News::class,
        'craftsman' => \App\Models\Craftsman::class,
        'driver' => \App\Models\Driver::class,
        'shop' => \App\Models\Shop::class,
        'transport' => \App\Models\Transport::class,
        'library_item' => \App\Models\LibraryItem::class,
        'quran_teacher' => \App\Models\QuranTeacher::class,
    ];

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'reportable_type' => ['required', Rule::in(array_keys(self::REPORTABLES))],
            'reportable_id' => ['required', 'integer', 'min:1'],
            'reason' => ['required', 'string', 'max:100'],
            'note' => ['nullable', 'string', 'max:1000'],
        ]);

        $class = self::REPORTABLES[$data['reportable_type']];

        $target = $class::find($data['reportable_id']);

        if (! $target) {
            abort(response()->json(['message' => 'المحتوى المُبلّغ عنه غير موجود.'], 404));
        }

        $report = new Report([
            'reason' => $data['reason'],
            'note' => $data['note'] ?? null,
            'status' => 'pending',
        ]);
        $report->user_id = $request->user()->id;
        $report->reportable()->associate($target);
        $report->save();

        return response()->json([
            'message' => 'تم إرسال الإبلاغ للإدارة، شكرًا لمساهمتك.',
        ], 201);
    }
}
