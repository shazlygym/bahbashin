<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;

class UserController extends Controller
{
    public function index(Request $request)
    {
        $users = User::query()
            ->when($request->filled('q'), function ($query) use ($request) {
                $term = '%'.$request->query('q').'%';
                $query->where('name', 'like', $term)->orWhere('phone', 'like', $term);
            })
            ->latest()
            ->paginate(20)
            ->withQueryString();

        return view('admin.users', compact('users'));
    }

    public function toggleBlock(User $user)
    {
        if ($user->isAdmin()) {
            return back()->withErrors(['لا يمكن إيقاف حساب أدمن.']);
        }

        $user->update(['is_blocked' => ! $user->is_blocked]);

        return back()->with('success', $user->is_blocked ? 'تم إيقاف المستخدم.' : 'تم تنشيط المستخدم.');
    }

    public function toggleAdmin(User $user, Request $request)
    {
        if ($user->id === (int) $request->session()->get('admin_id')) {
            return back()->withErrors(['لا يمكن تغيير صلاحية الحساب الحالي.']);
        }

        $user->update(['role' => $user->isAdmin() ? 'user' : 'admin']);

        return back()->with('success', $user->isAdmin() ? 'تم ترقية المستخدم لأدمن.' : 'تم تحويله لمستخدم عادي.');
    }
}
