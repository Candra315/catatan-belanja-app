<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Tests\TestCase;
use App\Models\User;
use App\Models\ShoppingList;
use App\Models\ShoppingListItem;
use App\Models\Category; // Tambahkan ini
use App\Models\Expense; // Tambahkan ini untuk purchase test
use Laravel\Sanctum\Sanctum;

class ShoppingListItemApiTest extends TestCase
{
    use RefreshDatabase;
    use WithFaker;

    protected $user;
    protected $shoppingList;

    protected function setUp(): void
    {
        parent::setUp();
        $this->user = User::factory()->create();
        Sanctum::actingAs($this->user);
        $this->shoppingList = ShoppingList::factory()->create(['user_id' => $this->user->id]);
    }

    /** @test */
    public function a_user_can_add_an_item_to_their_shopping_list()
    {
        $category = Category::factory()->create(['user_id' => $this->user->id]);

        $response = $this->postJson('/api/shopping-lists/' . $this->shoppingList->id . '/items', [
            'name' => 'Apel',
            'quantity' => 2,
            'price' => 15000.00,
            'category_id' => $category->id,
        ]);

        $response->assertStatus(201)
                 ->assertJson([
                     'name' => 'Apel',
                     'quantity' => 2,
                     'price' => 15000.00,
                     'shopping_list_id' => $this->shoppingList->id,
                     'category_id' => $category->id,
                 ]);

        $this->assertDatabaseHas('shopping_list_items', [
            'name' => 'Apel',
            'shopping_list_id' => $this->shoppingList->id,
        ]);
    }

    /** @test */
    public function item_name_and_quantity_are_required()
    {
        $response = $this->postJson('/api/shopping-lists/' . $this->shoppingList->id . '/items', [
            'price' => 10000,
        ]);

        $response->assertStatus(422)
                 ->assertJsonValidationErrors(['name', 'quantity']);
    }

    /** @test */
    public function a_user_cannot_add_item_to_another_users_shopping_list()
    {
        $otherUser = User::factory()->create();
        $otherShoppingList = ShoppingList::factory()->create(['user_id' => $otherUser->id]);

        $response = $this->postJson('/api/shopping-lists/' . $otherShoppingList->id . '/items', [
            'name' => 'Apel',
            'quantity' => 2,
        ]);

        $response->assertStatus(403);
    }

    /** @test */
    public function a_user_can_view_items_in_their_shopping_list()
    {
        ShoppingListItem::factory()->create(['shopping_list_id' => $this->shoppingList->id, 'name' => 'Item 1']);
        ShoppingListItem::factory()->create(['shopping_list_id' => $this->shoppingList->id, 'name' => 'Item 2']);

        $otherShoppingList = ShoppingList::factory()->create(['user_id' => User::factory()->create()->id]);
        ShoppingListItem::factory()->create(['shopping_list_id' => $otherShoppingList->id, 'name' => 'Item Lain']);


        $response = $this->getJson('/api/shopping-lists/' . $this->shoppingList->id . '/items');

        $response->assertStatus(200)
                 ->assertJsonCount(2, 'data')
                 ->assertJsonFragment(['name' => 'Item 1'])
                 ->assertJsonFragment(['name' => 'Item 2'])
                 ->assertJsonMissing(['name' => 'Item Lain']);
    }

    /** @test */
    public function a_user_can_view_a_specific_item_in_their_shopping_list()
    {
        $item = ShoppingListItem::factory()->create(['shopping_list_id' => $this->shoppingList->id, 'name' => 'Susu']);

        $response = $this->getJson('/api/shopping-lists/' . $this->shoppingList->id . '/items/' . $item->id);

        $response->assertStatus(200)
                 ->assertJson([
                     'name' => 'Susu',
                 ]);
    }

    /** @test */
    public function a_user_cannot_view_item_from_another_users_shopping_list()
    {
        $otherUser = User::factory()->create();
        $otherShoppingList = ShoppingList::factory()->create(['user_id' => $otherUser->id]);
        $item = ShoppingListItem::factory()->create(['shopping_list_id' => $otherShoppingList->id]);

        $response = $this->getJson('/api/shopping-lists/' . $otherShoppingList->id . '/items/' . $item->id);

        $response->assertStatus(403);
    }

    /** @test */
    public function a_user_can_update_an_item_in_their_shopping_list()
    {
        $item = ShoppingListItem::factory()->create(['shopping_list_id' => $this->shoppingList->id, 'name' => 'Roti', 'quantity' => 1]);
        $newCategory = Category::factory()->create(['user_id' => $this->user->id]);

        $response = $this->putJson('/api/shopping-lists/' . $this->shoppingList->id . '/items/' . $item->id, [
            'name' => 'Roti Gandum',
            'quantity' => 3,
            'price' => 25000.00,
            'purchased' => true,
            'category_id' => $newCategory->id,
        ]);

        $response->assertStatus(200)
                 ->assertJson([
                     'name' => 'Roti Gandum',
                     'quantity' => 3,
                     'price' => 25000.00,
                     'purchased' => true,
                     'category_id' => $newCategory->id,
                 ]);

        $this->assertDatabaseHas('shopping_list_items', [
            'id' => $item->id,
            'name' => 'Roti Gandum',
            'purchased' => true,
            'category_id' => $newCategory->id,
        ]);
    }

    /** @test */
    public function a_user_cannot_update_item_from_another_users_shopping_list()
    {
        $otherUser = User::factory()->create();
        $otherShoppingList = ShoppingList::factory()->create(['user_id' => $otherUser->id]);
        $item = ShoppingListItem::factory()->create(['shopping_list_id' => $otherShoppingList->id]);

        $response = $this->putJson('/api/shopping-lists/' . $otherShoppingList->id . '/items/' . $item->id, [
            'name' => 'Coba Update',
        ]);

        $response->assertStatus(403);
    }

    /** @test */
    public function a_user_can_mark_an_item_as_purchased_and_creates_an_expense()
    {
        $item = ShoppingListItem::factory()->create([
            'shopping_list_id' => $this->shoppingList->id,
            'name' => 'Kentang',
            'purchased' => false,
            'actual_price' => null,
            'category_id' => Category::factory()->create(['user_id' => $this->user->id])->id,
        ]);

        $response = $this->putJson('/api/shopping-list-items/' . $item->id . '/purchase', [
            'actual_price' => 12500.00,
        ]);

        $response->assertStatus(200)
                 ->assertJson([
                     'purchased' => true,
                     'actual_price' => '12500.00',
                 ]);

        $this->assertDatabaseHas('shopping_list_items', [
            'id' => $item->id,
            'purchased' => true,
            'actual_price' => 12500.00,
        ]);

        // Assert that an expense record was created
        $this->assertDatabaseHas('expenses', [
            'user_id' => $this->user->id,
            'shopping_list_item_id' => $item->id,
            'amount' => 12500.00,
            'category_id' => $item->category_id,
            'description' => 'Pembelian Kentang (Daftar Belanja: ' . $this->shoppingList->name . ')',
        ]);
    }

    /** @test */
    public function a_user_cannot_purchase_another_users_shopping_list_item()
    {
        $otherUser = User::factory()->create();
        $otherShoppingList = ShoppingList::factory()->create(['user_id' => $otherUser->id]);
        $item = ShoppingListItem::factory()->create(['shopping_list_id' => $otherShoppingList->id]);

        $response = $this->putJson('/api/shopping-list-items/' . $item->id . '/purchase', [
            'actual_price' => 10000,
        ]);

        $response->assertStatus(403);
    }


    /** @test */
    public function a_user_can_delete_an_item_from_their_shopping_list()
    {
        $item = ShoppingListItem::factory()->create(['shopping_list_id' => $this->shoppingList->id]);

        $response = $this->deleteJson('/api/shopping-lists/' . $this->shoppingList->id . '/items/' . $item->id);

        $response->assertStatus(204);

        $this->assertDatabaseMissing('shopping_list_items', [
            'id' => $item->id,
        ]);
    }

    /** @test */
    public function a_user_cannot_delete_item_from_another_users_shopping_list()
    {
        $otherUser = User::factory()->create();
        $otherShoppingList = ShoppingList::factory()->create(['user_id' => $otherUser->id]);
        $item = ShoppingListItem::factory()->create(['shopping_list_id' => $otherShoppingList->id]);

        $response = $this->deleteJson('/api/shopping-lists/' . $otherShoppingList->id . '/items/' . $item->id);

        $response->assertStatus(403);
    }
}
