<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use App\Models\DisneyChar;

class Franchise extends Model
{
    protected $fillable = [
        'name',
    ];

    public function disneyChars()
    {
        return $this->hasMany(DisneyChar::class);
    }
}
