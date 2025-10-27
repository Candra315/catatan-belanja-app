<?php

namespace Database\Factories;

use App\Models\Expense;
use App\Models\User;
use App\Models\Category;
use App\Models\ShoppingListItem;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Carbon;

class ExpenseFactory extends Factory
{
    /**
     * The name of the factory's corresponding model.
     *
     * @var string
     */
    protected $model = Expense::class;

    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'shopping_list_item_id' => null, // Default null, bisa di-set nanti
            'category_id' => Category::factory(), // Bisa null
            'description' => $this->faker->sentence(4) . ' ' . $this->faker->randomElement(['(Coffee)', '(Lunch)', '(Transport)']),
            'amount' => $this->faker->randomFloat(2, 10000, 500000),
            'spent_at' => $this->faker->dateTimeBetween('-1 year', 'now'),
        ];
    }

    /**
     * Indicate that the expense is associated with a shopping list item.
     */
    public function withShoppingListItem(): static
    {
        return $this->state(fn (array $attributes) => [
            'shopping_list_item_id' => ShoppingListItem::factory()->purchased(),
            // Ensure the user_id and category_id match if possible,
            // or let the factory handle its own user/category creation.
            // For simplicity in seeding, the factories might create new related models.
        ]);
    }

    /**
     * Indicate that the expense has no category.
     */
    public function noCategory(): static
    {
        return $this->state(fn (array $attributes) => [
            'category_id' => null,
        ]);
    }
}
