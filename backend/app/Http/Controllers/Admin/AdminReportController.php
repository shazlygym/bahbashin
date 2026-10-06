<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Report;
use Illuminate\Http\Request;

class AdminReportController extends Controller
{
    public function index(Request $request)
    {
        $reports = Report::query()
            ->with('user', 'reportable')
            ->when(in_array($request->query('status'), ['pending', 'resolved', 'dismissed']),
                fn ($q) => $q->where('status', $request->query('status')),
                fn ($q) => $q->where('status', 'pending'))
            ->latest()
            ->paginate(20)
            ->withQueryString();

        return view('admin.reports', compact('reports'));
    }

    public function resolve(Request $request, Report $report)
    {
        $report->update([
            'status' => $request->input('action') === 'dismiss' ? 'dismissed' : 'resolved',
            'handled_by' => $request->session()->get('admin_id'),
        ]);

        return back()->with('success', 'تم التعامل مع الإبلاغ.');
    }

    /** حذف المحتوى المُبلّغ عنه نهائيًا */
    public function deleteContent(Report $report)
    {
        $content = $report->reportable;

        if ($content) {
            $content->delete();
        }

        $report->update([
            'status' => 'resolved',
            'handled_by' => $report->handled_by ?? request()->session()->get('admin_id'),
        ]);

        return back()->with('success', 'تم حذف المحتوى المُبلّغ عنه.');
    }
}
