<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Ad;
use App\Models\Category;
use App\Models\Craftsman;
use App\Models\Death;
use App\Models\DeliveryOrder;
use App\Models\Doctor;
use App\Models\Driver;
use App\Models\LibraryItem;
use App\Models\LostItem;
use App\Models\News;
use App\Models\Report;
use App\Models\Shop;
use App\Models\Transport;
use App\Models\User;

class DashboardController extends Controller
{
    public function index()
    {
        $stats = [
            'users' => User::count(),
            'blocked_users' => User::where('is_blocked', true)->count(),
            'news' => News::count(),
            'ads' => Ad::count(),
            'lost_items' => LostItem::count(),
            'deaths' => Death::count(),
            'doctors' => Doctor::count(),
            'craftsmen' => Craftsman::count(),
            'drivers' => Driver::count(),
            'shops' => Shop::count(),
            'transports' => Transport::count(),
            'library_items' => LibraryItem::count(),
            'categories' => Category::count(),
            'pending_orders' => DeliveryOrder::where('status', 'pending')->count(),
            'pending_reports' => Report::where('status', 'pending')->count(),
        ];

        $latestReports = Report::query()
            ->with('user', 'reportable')
            ->where('status', 'pending')
            ->latest()
            ->limit(6)
            ->get();

        $latestOrders = DeliveryOrder::query()
            ->with('user', 'shop')
            ->whereIn('status', ['pending', 'accepted', 'on_the_way'])
            ->latest()
            ->limit(6)
            ->get();

        return view('admin.dashboard', compact('stats', 'latestReports', 'latestOrders'));
    }
}
