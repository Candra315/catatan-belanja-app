<?php

namespace Database\Seeders;

use App\Models\Reminder;
use App\Models\User;
use App\Models\ShoppingList;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class ReminderSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $users = User::all();

        foreach ($users as $user) {
            // Buat beberapa reminder yang terkait dengan shopping list
            $shoppingLists = ShoppingList::where('user_id', $user->id)->inRandomOrder()->limit(3)->get();
            foreach ($shoppingLists as $shoppingList) {
                Reminder::factory()->create([
                    'user_id' => $user->id,
                    'shopping_list_id' => $shoppingList->id,
                ]);
            }

            // Buat beberapa reminder umum tanpa shopping list
            Reminder::factory()->count(2)->noShoppingList()->create([
                'user_id' => $user->id,
            ]);

            // Buat beberapa reminder yang sudah dipicu
            Reminder::factory()->count(1)->fired()->create([
                'user_id' => $user->id,
            ]);
        }
    }
}
