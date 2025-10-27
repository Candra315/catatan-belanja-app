<?php

namespace Database\Seeders;

use App\Models\ShoppingList;
use App\Models\User;
use App\Models\ShoppingListItem;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class ShoppingListSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $users = User::all();

        foreach ($users as $user) {
            // Buat beberapa daftar belanja untuk setiap user
            ShoppingList::factory()->count(3)->create(['user_id' => $user->id])
                ->each(function ($shoppingList) {
                    // Setiap daftar belanja memiliki beberapa item
                    ShoppingListItem::factory()->count(rand(3, 7))->create([
                        'shopping_list_id' => $shoppingList->id,
                        // category_id akan dibuat oleh factory sendiri atau bisa di-assign manual
                    ]);
                });

            // Buat beberapa daftar belanja yang sudah selesai
            ShoppingList::factory()->count(2)->completed()->create(['user_id' => $user->id])
                ->each(function ($shoppingList) {
                    ShoppingListItem::factory()->count(rand(2, 5))->purchased()->create([
                        'shopping_list_id' => $shoppingList->id,
                    ]);
                });
        }
    }
}
