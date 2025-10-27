<?php

namespace Database\Factories;

use App\Models\Reminder;
use App\Models\User;
use App\Models\ShoppingList;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Carbon;

class ReminderFactory extends Factory
{
    /**
     * The name of the factory's corresponding model.
     *
     * @var string
     */
    protected $model = Reminder::class;

    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'shopping_list_id' => ShoppingList::factory(), // Bisa null
            'title' => $this->faker->sentence(3),
            'description' => $this->faker->paragraph(),
            'remind_at' => $this->faker->dateTimeBetween('now', '+1 year'),
            'fired' => $this->faker->boolean(10), // 10% kemungkinan sudah dipicu
        ];
    }

    /**
     * Indicate that the reminder is fired.
     */
    public function fired(): static
    {
        return $this->state(fn (array $attributes) => [
            'fired' => true,
            'remind_at' => $this->faker->dateTimeBetween('-1 year', 'now'), // Untuk reminder yang sudah lewat
        ]);
    }

    /**
     * Indicate that the reminder is not associated with a shopping list.
     */
    public function noShoppingList(): static
    {
        return $this->state(fn (array $attributes) => [
            'shopping_list_id' => null,
        ]);
    }
}
