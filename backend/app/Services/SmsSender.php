<?php

namespace App\Services;

interface SmsSender
{
    /** إرسال رسالة SMS لرقم هاتف */
    public function send(string $phone, string $message): void;
}
