<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Tests\TestCase;
use App\Models\User;
use App\Models\Expense;
use App\Models\Category;
use App\Models\ShoppingList; // Digunakan untuk membuat ShoppingListItem
use App\Models\ShoppingListItem; // Digunakan untuk membuat ShoppingListItem
use Laravel\Sanctum\Sanctum;
use Illuminate\Support\Carbon;

class ExpenseApiTest extends TestCase
{
    use RefreshDatabase;
    use WithFaker;

    protected $user;

    protected function setUp(): void
    {
        parent::setUp();
        $this->user = User::factory()->create();
        Sanctum::actingAs($this->user);
    }

    /** @test */
    public function a_user_can_create_an_expense()
    {
        $category = Category::factory()->create(['user_id' => $this->user->id]);
        $shoppingList = ShoppingList::factory()->create(['user_id' => $this->user->id]);
        $shoppingListItem = ShoppingListItem::factory()->create(['shopping_list_id' => $shoppingList->id, 'category_id' => $category->id]);

        $response = $this->postJson('/api/expenses', [
            'description' => 'Beli Kopi',
            'amount' => 35000.00,
            'spent_at' => Carbon::yesterday()->format('Y-m-d H:i:s'),
            'category_id' => $category->id,
            'shopping_list_item_id' => $shoppingListItem->id,
        ]);

        $response->assertStatus(201)
                 ->assertJson([
                     'description' => 'Beli Kopi',
                     'amount' => '35000.00', // Pastikan format string karena decimal
                     'user_id' => $this->user->id,
                 ]);

        $this->assertDatabaseHas('expenses', [
            'description' => 'Beli Kopi',
            'user_id' => $this->user->id,
            'category_id' => $category->id,
            'shopping_list_item_id' => $shoppingListItem->id,
        ]);
    }

    /** @test */
    public function expense_description_amount_and_spent_at_are_required()
    {
        $response = $this->postJson('/api/expenses', []);

        $response->assertStatus(422)
                 ->assertJsonValidationErrors(['description', 'amount', 'spent_at']);
    }

    /** @test */
    public function a_user_can_view_their_expenses()
    {
        Expense::factory()->create(['user_id' => $this->user->id, 'description' => 'Makan Siang']);
        Expense::factory()->create(['user_id' => $this->user->id, 'description' => 'Transportasi']);
        Expense::factory()->create(['user_id' => User::factory()->create()->id, 'description' => 'Pengeluaran Orang Lain']);

        $response = $this->getJson('/api/expenses');

        $response->assertStatus(200)
                 ->assertJsonCount(2, 'data')
                 ->assertJsonFragment(['description' => 'Makan Siang'])
                 ->assertJsonFragment(['description' => 'Transportasi'])
                 ->assertJsonMissing(['description' => 'Pengeluaran Orang Lain']);
    }

    /** @test */
    public function a_user_can_view_a_specific_expense()
    {
        $expense = Expense::factory()->create(['user_id' => $this->user->id, 'description' => 'Bayar Parkir']);

        $response = $this->getJson('/api/expenses/' . $expense->id);

        $response->assertStatus(200)
                 ->assertJson([
                     'description' => 'Bayar Parkir',
                 ]);
    }

    /** @test */
    public function a_user_cannot_view_another_users_expense()
    {
        $otherUser = User::factory()->create();
        $expense = Expense::factory()->create(['user_id' => $otherUser->id]);

        $response = $this->getJson('/api/expenses/' . $expense->id);

        $response->assertStatus(403);
    }

    /** @test */
    public function a_user_can_update_their_expense()
    {
        $expense = Expense::factory()->create(['user_id' => $this->user->id, 'description' => 'Pengeluaran Lama', 'amount' => 10000]);
        $newCategory = Category::factory()->create(['user_id' => $this->user->id]);

        $response = $this->putJson('/api/expenses/' . $expense->id, [
            'description' => 'Pengeluaran Baru',
            'amount' => 15000.00,
            'category_id' => $newCategory->id,
        ]);

        $response->assertStatus(200)
                 ->assertJson([
                     'description' => 'Pengeluaran Baru',
                     'amount' => '15000.00',
                     'category_id' => $newCategory->id,
                 ]);

        $this->assertDatabaseHas('expenses', [
            'id' => $expense->id,
            'description' => 'Pengeluaran Baru',
            'amount' => 15000.00,
            'category_id' => $newCategory->id,
        ]);
    }

    /** @test */
    public function a_user_cannot_update_another_users_expense()
    {
        $otherUser = User::factory()->create();
        $expense = Expense::factory()->create(['user_id' => $otherUser->id]);

        $response = $this->putJson('/api/expenses/' . $expense->id, [
            'description' => 'Coba Update',
        ]);

        $response->assertStatus(403);
    }

    /** @test */
    public function a_user_can_delete_their_expense()
    {
        $expense = Expense::factory()->create(['user_id' => $this->user->id]);

        $response = $this->deleteJson('/api/expenses/' . $expense->id);

        $response->assertStatus(204);

        $this->assertDatabaseMissing('expenses', [
            'id' => $expense->id,
        ]);
    }

    /** @test */
    public function a_user_cannot_delete_another_users_expense()
    {
        $otherUser = User::factory()->create();
        $expense = Expense::factory()->create(['user_id' => $otherUser->id]);

        $response = $this->deleteJson('/api/expenses/' . $expense->id);

        $response->assertStatus(403);
    }

    /** @test */
    public function a_user_can_get_an_expense_summary()
    {
        // Create expenses for the user
        $categoryFood = Category::factory()->create(['user_id' => $this->user->id, 'name' => 'Food']);
        $categoryTransport = Category::factory()->create(['user_id' => $this->user->id, 'name' => 'Transport']);
        $categoryOthers = Category::factory()->create(['user_id' => $this->user->id, 'name' => 'Others']);

        Expense::factory()->create([
            'user_id' => $this->user->id,
            'amount' => 50000,
            'category_id' => $categoryFood->id,
            'spent_at' => Carbon::today(),
        ]);
        Expense::factory()->create([
            'user_id' => $this->user->id,
            'amount' => 25000,
            'category_id' => $categoryFood->id,
            'spent_at' => Carbon::yesterday(),
        ]);
        Expense::factory()->create([
            'user_id' => $this->user->id,
            'amount' => 15000,
            'category_id' => $categoryTransport->id,
            'spent_at' => Carbon::today(),
        ]);
        Expense::factory()->create([
            'user_id' => $this->user->id,
            'amount' => 10000,
            'category_id' => null, // No category
            'description' => 'Misc Expense',
            'spent_at' => Carbon::today(),
        ]);

        // Create an expense for another user (should not be included)
        Expense::factory()->create([
            'user_id' => User::factory()->create()->id,
            'amount' => 100000,
            'description' => 'Others Expense',
            'spent_at' => Carbon::today(),
        ]);

        $response = $this->getJson('/api/expenses/summary');

        $response->assertStatus(200)
                 ->assertJson([
                     'summary_by_category' => [
                         ['category_name' => 'Food', 'total_amount' => '75000.00'],
                         ['category_name' => 'Transport', 'total_amount' => '15000.00'],
                         ['category_name' => null, 'total_amount' => '10000.00'], // For expenses without category
                     ],
                     'total_overall' => '100000.00', // 50000 + 25000 + 15000 + 10000
                 ]);

        // Test with date filtering
        $response = $this->getJson('/api/expenses/summary?start_date=' . Carbon::today()->format('Y-m-d'));
        $response->assertStatus(200)
                 ->assertJson([
                     'summary_by_category' => [
                         ['category_name' => 'Food', 'total_amount' => '50000.00'],
                         ['category_name' => 'Transport', 'total_amount' => '15000.00'],
                         ['category_name' => null, 'total_amount' => '10000.00'],
                     ],
                     'total_overall' => '75000.00', // 50000 + 15000 + 10000
                 ]);
    }
}
