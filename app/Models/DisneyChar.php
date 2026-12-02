<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use App\Models\Franchise;
use HasFactory;

class DisneyChar extends Model
{
    protected $fillable = [
        'user_id',
        'name',
        'image',
        'origin_film',
        'notes',
        'franchise_id'
    ];

    protected $appends = ['image_url'];

    public function franchise()
    {
        return $this->belongsTo(Franchise::class);
    }

    public function getImageUrlAttribute(): ?string
    {
        return $this->image ? asset('storage/' . $this->image) : null;
    }
}
