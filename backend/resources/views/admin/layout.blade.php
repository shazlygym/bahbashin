<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>@yield('title', config('admin.title'))</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Tajawal:wght@400;500;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #2D5F3F;
            --primary-dark: #234A32;
            --secondary: #D4A93D;
            --accent: #3DBFB0;
            --bg: #FAFAF7;
            --card: #FFFFFF;
            --text: #1F2937;
            --muted: #6B7280;
            --border: #E5E7EB;
            --danger: #DC2626;
            --radius: 16px;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Tajawal', 'Segoe UI', Tahoma, sans-serif;
            background: var(--bg); color: var(--text); font-size: 15px;
        }
        .layout { display: flex; min-height: 100vh; }
        .sidebar {
            width: 250px; background: var(--primary); color: #fff;
            padding: 24px 0; flex-shrink: 0; position: sticky; top: 0; height: 100vh; overflow-y: auto;
        }
        .sidebar .brand { padding: 0 24px 20px; border-bottom: 1px solid rgba(255,255,255,.15); margin-bottom: 16px; }
        .sidebar .brand h1 { font-size: 22px; font-weight: 800; }
        .sidebar .brand p { font-size: 12px; opacity: .75; margin-top: 4px; }
        .sidebar a {
            display: block; padding: 11px 24px; color: rgba(255,255,255,.85);
            text-decoration: none; font-weight: 500; font-size: 14.5px;
            border-inline-start: 3px solid transparent;
        }
        .sidebar a:hover { background: rgba(255,255,255,.08); color: #fff; }
        .sidebar a.active { background: rgba(255,255,255,.12); color: #fff; border-inline-start-color: var(--secondary); }
        .sidebar .section-title { padding: 18px 24px 6px; font-size: 11.5px; letter-spacing: .5px; opacity: .55; }
        .main { flex: 1; padding: 28px 32px; max-width: 1100px; }
        .topbar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; }
        .topbar h2 { font-size: 21px; font-weight: 800; color: var(--primary); }
        .btn {
            display: inline-block; padding: 9px 20px; border-radius: 10px; border: none; cursor: pointer;
            font-family: inherit; font-size: 14px; font-weight: 700; text-decoration: none; text-align: center;
        }
        .btn-primary { background: var(--primary); color: #fff; }
        .btn-primary:hover { background: var(--primary-dark); }
        .btn-secondary { background: var(--secondary); color: #fff; }
        .btn-danger { background: #FEE2E2; color: var(--danger); }
        .btn-outline { background: transparent; color: var(--primary); border: 1.5px solid var(--primary); }
        .btn-sm { padding: 6px 14px; font-size: 13px; border-radius: 8px; }
        .card { background: var(--card); border-radius: var(--radius); border: 1px solid var(--border); padding: 22px; }
        table { width: 100%; border-collapse: collapse; }
        th { text-align: right; font-size: 12.5px; color: var(--muted); font-weight: 700; padding: 10px 12px; border-bottom: 2px solid var(--border); }
        td { padding: 12px; border-bottom: 1px solid var(--border); font-size: 14px; vertical-align: top; }
        tr:hover td { background: #F9FAFB; }
        .badge { display: inline-block; padding: 3px 10px; border-radius: 99px; font-size: 12px; font-weight: 700; }
        .badge-green { background: #D1FAE5; color: #065F46; }
        .badge-red { background: #FEE2E2; color: #991B1B; }
        .badge-gray { background: #F3F4F6; color: #374151; }
        .badge-gold { background: #FEF3C7; color: #92400E; }
        .alert { padding: 12px 18px; border-radius: 12px; margin-bottom: 18px; font-weight: 500; }
        .alert-success { background: #D1FAE5; color: #065F46; }
        .alert-error { background: #FEE2E2; color: #991B1B; }
        .form-group { margin-bottom: 18px; }
        .form-group label { display: block; font-weight: 700; font-size: 13.5px; margin-bottom: 7px; color: var(--text); }
        .form-group input[type=text], .form-group input[type=number], .form-group input[type=date],
        .form-group input[type=datetime-local], .form-group select, .form-group textarea {
            width: 100%; padding: 10px 14px; border: 1.5px solid var(--border); border-radius: 10px;
            font-family: inherit; font-size: 14.5px; background: #fff; color: var(--text);
        }
        .form-group textarea { min-height: 110px; resize: vertical; }
        .form-group input:focus, .form-group select:focus, .form-group textarea:focus {
            outline: none; border-color: var(--accent);
        }
        .form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 0 24px; }
        .form-grid .full { grid-column: 1 / -1; }
        .checkbox-row { display: flex; align-items: center; gap: 10px; }
        .checkbox-row input { width: 18px; height: 18px; accent-color: var(--primary); }
        .search-bar { display: flex; gap: 10px; margin-bottom: 18px; }
        .search-bar input { flex: 1; padding: 10px 16px; border: 1.5px solid var(--border); border-radius: 10px; font-family: inherit; }
        .pagination { display: flex; gap: 6px; margin-top: 20px; justify-content: center; }
        .pagination a, .pagination span { padding: 7px 14px; border-radius: 8px; background: #fff; border: 1px solid var(--border); color: var(--text); text-decoration: none; font-size: 13.5px; }
        .pagination .active { background: var(--primary); color: #fff; border-color: var(--primary); }
        .pagination .disabled { color: #bbb; }
        .stats-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(160px, 1fr)); gap: 14px; margin-bottom: 28px; }
        .stat-card { background: #fff; border: 1px solid var(--border); border-radius: var(--radius); padding: 18px; }
        .stat-card .num { font-size: 26px; font-weight: 800; color: var(--primary); }
        .stat-card .lbl { font-size: 13px; color: var(--muted); margin-top: 2px; }
        .thumb { width: 52px; height: 52px; object-fit: cover; border-radius: 10px; border: 1px solid var(--border); }
        .empty { text-align: center; color: var(--muted); padding: 40px 0; }
        .actions-cell { display: flex; gap: 6px; }
        .img-preview { max-width: 140px; max-height: 140px; border-radius: 12px; margin-top: 8px; border: 1px solid var(--border); }
        @media (max-width: 900px) {
            .layout { flex-direction: column; }
            .sidebar { width: 100%; height: auto; position: static; }
            .form-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
<div class="layout">
    <aside class="sidebar">
        <div class="brand">
            <h1>بهبشين</h1>
            <p>لوحة تحكم إدارة التطبيق</p>
        </div>

        <a href="{{ route('admin.dashboard') }}" class="{{ request()->routeIs('admin.dashboard') ? 'active' : '' }}">الرئيسية</a>

        <div class="section-title">المحتوى</div>
        @foreach(config('admin.modules') as $key => $module)
            <a href="{{ route('admin.module.index', $key) }}" class="{{ request()->routeIs('admin.module.*') && request()->route('module') === $key ? 'active' : '' }}">{{ $module['label'] }}</a>
        @endforeach

        <div class="section-title">الإدارة</div>
        <a href="{{ route('admin.users') }}" class="{{ request()->routeIs('admin.users*') ? 'active' : '' }}">المستخدمين</a>
        <a href="{{ route('admin.reports') }}" class="{{ request()->routeIs('admin.reports*') ? 'active' : '' }}">الإبلاغات</a>

        <div class="section-title">الحساب</div>
        <form method="POST" action="{{ route('admin.logout') }}">
            @csrf
            <a href="#" onclick="this.closest('form').submit(); return false;">تسجيل الخروج</a>
        </form>
    </aside>

    <main class="main">
        @if(session('success'))
            <div class="alert alert-success">{{ session('success') }}</div>
        @endif
        @if($errors->any())
            <div class="alert alert-error">
                <ul style="list-style:none">
                    @foreach($errors->all() as $error)
                        <li>{{ $error }}</li>
                    @endforeach
                </ul>
            </div>
        @endif

        @yield('content')
    </main>
</div>
</body>
</html>
