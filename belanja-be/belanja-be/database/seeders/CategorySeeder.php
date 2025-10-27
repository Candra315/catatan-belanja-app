<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class CategorySeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Ambil semua user yang ada
        $users = User::all();

        // Buat kategori untuk setiap user
        foreach ($users as $user) {
            Category::factory()->count(5)->create([
                'user_id' => $user->id,
            ]);
        }
    }
}
