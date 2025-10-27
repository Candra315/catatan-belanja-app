<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ShoppingListItem extends Model
{
    use HasFactory;

    protected $fillable = [
        'shopping_list_id',
        'category_id',
        'name',
        'quantity',
        'price',
        'actual_price',
        'purchased',
    ];

    protected $casts = [
        'purchased' => 'boolean',
    ];

    public function shoppingList()
    {
        return $this->belongsTo(ShoppingList::class);
    }

    public function category()
    {
        return $this->belongsTo(Category::class);
    }

    public function expense()
    {
        return $this->hasOne(Expense::class);
    }
}
