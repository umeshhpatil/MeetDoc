<?php

namespace App\Enums;

enum AppointmentStatus: string
{
    case Pending = 'pending';
    case Approved = 'approved';
    case CounterProposed = 'counter_proposed';
    case Declined = 'declined';
    case Cancelled = 'cancelled';
    case Completed = 'completed';
    case NoShow = 'no_show';

    /** Statuses that hold a slot (spec section 6). */
    public function holdsSlot(): bool
    {
        return $this === self::Pending || $this === self::Approved;
    }
}
