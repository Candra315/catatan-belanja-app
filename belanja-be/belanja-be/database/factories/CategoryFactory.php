<?php

namespace Database\Factories;

use App\Models\Category;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class CategoryFactory extends Factory
{
    /**
     * The name of the factory's corresponding model.
     *
     * @var string
     */
    protected $model = Category::class;

    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'user_id' => User::factory(), // Akan membuat user baru jika tidak ditentukan
            'name' => $this->faker->unique()->word() . ' ' . $this->faker->randomElement(['Belanja', 'Rumah', 'Pribadi']),
            'description' => $this->faker->sentence(),
        ];
    }
}
