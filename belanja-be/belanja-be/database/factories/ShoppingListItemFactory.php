<?php

namespace Database\Factories;

use App\Models\ShoppingListItem;
use App\Models\ShoppingList;
use App\Models\Category;
use Illuminate\Database\Eloquent\Factories\Factory;

class ShoppingListItemFactory extends Factory
{
    /**
     * The name of the factory's corresponding model.
     *
     * @var string
     */
    protected $model = ShoppingListItem::class;

    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'shopping_list_id' => ShoppingList::factory(),
            'category_id' => Category::factory(),
            'name' => $this->faker->word() . ' ' . $this->faker->randomElement(['(1kg)', '(2pcs)', '(Box)']),
            'quantity' => $this->faker->numberBetween(1, 10),
            'price' => $this->faker->randomFloat(2, 5000, 100000), // Harga estimasi
            'actual_price' => null,
            'purchased' => false,
        ];
    }

    /**
     * Indicate that the item has been purchased.
     */
    public function purchased(): static
    {
        return $this->state(fn (array $attributes) => [
            'purchased' => true,
            'actual_price' => $this->faker->randomFloat(2, $attributes['price'] * 0.9, $attributes['price'] * 1.1),
        ]);
    }
}
