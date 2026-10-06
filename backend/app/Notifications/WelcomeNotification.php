<?php

namespace App\Notifications;

use App\Models\User;
use Illuminate\Notifications\Notification;

class WelcomeNotification extends Notification
{
    public function via(object $notifiable): array
    {
        return ['database'];
    }

    public function toArray(User $notifiable): array
    {
        return [
            'title' => 'أهلاً بيك في تطبيق بهبشين',
            'body' => 'حسابك اتفعل بنجاح. استكشف خدمات القرية كلها من الشاشة الرئيسية.',
        ];
    }
}
