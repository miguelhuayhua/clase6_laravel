<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Product extends Model
{
    protected $table = 'Products';
    protected $primaryKey = 'id';
    public $timestamps = false;

    protected $fillable = ['name', 'price'];
}
