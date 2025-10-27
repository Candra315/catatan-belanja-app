<?php

namespace Database\Seeders;

// use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        $this->call([
            UserSeeder::class,
            CategorySeeder::class, // Categories depends on Users
            ShoppingListSeeder::class, // ShoppingLists depends on Users and Categories (via ShoppingListItem)
            ReminderSeeder::class, // Reminders depends on Users and ShoppingLists
            ExpenseSeeder::class, // Expenses depends on Users, Categories, and ShoppingListItems
        ]);
    }
}
