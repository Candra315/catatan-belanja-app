<?php

namespace Database\Seeders;

use App\Models\Expense;
use App\Models\User;
use App\Models\ShoppingListItem;
use App\Models\Category;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class ExpenseSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $users = User::all();

        foreach ($users as $user) {
            // Buat beberapa expense acak dengan kategori
            Expense::factory()->count(10)->create([
                'user_id' => $user->id,
                'category_id' => Category::where('user_id', $user->id)->inRandomOrder()->first()->id ?? null,
            ]);

            // Buat beberapa expense yang terkait dengan item belanja yang sudah dibeli
            $purchasedItems = ShoppingListItem::whereHas('shoppingList', function ($query) use ($user) {
                $query->where('user_id', $user->id);
            })->where('purchased', true)->inRandomOrder()->limit(5)->get();

            foreach ($purchasedItems as $item) {
                // Hanya buat expense jika belum ada expense untuk item ini
                if (!$item->expense) {
                    Expense::factory()->create([
                        'user_id' => $user->id,
                        'shopping_list_item_id' => $item->id,
                        'category_id' => $item->category_id,
                        'description' => 'Pembelian ' . $item->name,
                        'amount' => $item->actual_price ?? $item->price ?? $this->faker->randomFloat(2, 1000, 50000),
                        'spent_at' => $item->updated_at, // Gunakan waktu pembelian
                    ]);
                }
            }

            // Buat beberapa expense tanpa kategori
            Expense::factory()->count(3)->noCategory()->create([
                'user_id' => $user->id,
            ]);
        }
    }
}
