<?php

namespace App\Policies;

use App\Models\User;
use Illuminate\Database\Eloquent\Model;

/**
 * سياسة عامة لمحتوى الأهالي (إعلانات، مفقودات، وفيات، مكتبة، طلبات دليفري):
 * المالك يعدل ويحذف محتواه، والأدمن يفعل كل شيء.
 */
class ContentPolicy
{
    public function before(User $user, string $ability): ?bool
    {
        return $user->isAdmin() ? true : null;
    }

    public function update(User $user, Model $content): bool
    {
        return (int) $content->user_id === (int) $user->id;
    }

    public function delete(User $user, Model $content): bool
    {
        return (int) $content->user_id === (int) $user->id;
    }
}
