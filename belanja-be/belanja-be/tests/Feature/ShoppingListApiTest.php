<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Tests\TestCase;
use App\Models\User;
use App\Models\ShoppingList;
use App\Models\ShoppingListItem;
use Laravel\Sanctum\Sanctum;

class ShoppingListApiTest extends TestCase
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
    public function a_user_can_create_a_shopping_list()
    {
        $response = $this->postJson('/api/shopping-lists', [
            'name' => 'Belanja Mingguan',
            'description' => 'Daftar belanja rutin untuk seminggu',
        ]);

        $response->assertStatus(201)
                 ->assertJson([
                     'name' => 'Belanja Mingguan',
                     'user_id' => $this->user->id,
                 ]);

        $this->assertDatabaseHas('shopping_lists', [
            'name' => 'Belanja Mingguan',
            'user_id' => $this->user->id,
        ]);
    }

    /** @test */
    public function shopping_list_name_is_required()
    {
        $response = $this->postJson('/api/shopping-lists', [
            'description' => 'Test',
        ]);

        $response->assertStatus(422)
                 ->assertJsonValidationErrors(['name']);
    }

    /** @test */
    public function a_user_can_view_their_shopping_lists()
    {
        ShoppingList::factory()->create(['user_id' => $this->user->id, 'name' => 'Daftar A']);
        ShoppingList::factory()->create(['user_id' => $this->user->id, 'name' => 'Daftar B']);
        ShoppingList::factory()->create(['user_id' => User::factory()->create()->id, 'name' => 'Daftar Orang Lain']);

        $response = $this->getJson('/api/shopping-lists');

        $response->assertStatus(200)
                 ->assertJsonCount(2, 'data')
                 ->assertJsonFragment(['name' => 'Daftar A'])
                 ->assertJsonFragment(['name' => 'Daftar B'])
                 ->assertJsonMissing(['name' => 'Daftar Orang Lain']);
    }

    /** @test */
    public function a_user_can_view_a_specific_shopping_list()
    {
        $shoppingList = ShoppingList::factory()->create(['user_id' => $this->user->id, 'name' => 'Belanja Liburan']);
        ShoppingListItem::factory()->count(2)->create(['shopping_list_id' => $shoppingList->id]);

        $response = $this->getJson('/api/shopping-lists/' . $shoppingList->id);

        $response->assertStatus(200)
                 ->assertJson([
                     'name' => 'Belanja Liburan',
                 ])
                 ->assertJsonStructure([
                     'data' => [
                         'id', 'name', 'description', 'completed', 'user_id', 'items'
                     ]
                 ])
                 ->assertJsonCount(2, 'data.items'); // Memastikan items dimuat
    }

    /** @test */
    public function a_user_cannot_view_another_users_shopping_list()
    {
        $otherUser = User::factory()->create();
        $shoppingList = ShoppingList::factory()->create(['user_id' => $otherUser->id]);

        $response = $this->getJson('/api/shopping-lists/' . $shoppingList->id);

        $response->assertStatus(403); // Unauthorized
    }

    /** @test */
    public function a_user_can_update_their_shopping_list()
    {
        $shoppingList = ShoppingList::factory()->create(['user_id' => $this->user->id, 'name' => 'Belanja Lama']);

        $response = $this->putJson('/api/shopping-lists/' . $shoppingList->id, [
            'name' => 'Belanja Baru',
            'description' => 'Deskripsi terbaru',
            'completed' => true,
        ]);

        $response->assertStatus(200)
                 ->assertJson([
                     'name' => 'Belanja Baru',
                     'description' => 'Deskripsi terbaru',
                     'completed' => true,
                 ]);

        $this->assertDatabaseHas('shopping_lists', [
            'id' => $shoppingList->id,
            'name' => 'Belanja Baru',
            'completed' => true,
        ]);
    }

    /** @test */
    public function a_user_can_mark_their_shopping_list_as_complete()
    {
        $shoppingList = ShoppingList::factory()->create(['user_id' => $this->user->id, 'completed' => false]);

        $response = $this->putJson('/api/shopping-lists/' . $shoppingList->id . '/complete');

        $response->assertStatus(200)
                 ->assertJson([
                     'completed' => true,
                 ]);

        $this->assertDatabaseHas('shopping_lists', [
            'id' => $shoppingList->id,
            'completed' => true,
        ]);
    }

    /** @test */
    public function a_user_cannot_update_another_users_shopping_list()
    {
        $otherUser = User::factory()->create();
        $shoppingList = ShoppingList::factory()->create(['user_id' => $otherUser->id]);

        $response = $this->putJson('/api/shopping-lists/' . $shoppingList->id, [
            'name' => 'Coba Update',
        ]);

        $response->assertStatus(403);
    }

    /** @test */
    public function a_user_can_delete_their_shopping_list()
    {
        $shoppingList = ShoppingList::factory()->create(['user_id' => $this->user->id]);

        $response = $this->deleteJson('/api/shopping-lists/' . $shoppingList->id);

        $response->assertStatus(204); // No Content

        $this->assertDatabaseMissing('shopping_lists', [
            'id' => $shoppingList->id,
        ]);
    }

    /** @test */
    public function a_user_cannot_delete_another_users_shopping_list()
    {
        $otherUser = User::factory()->create();
        $shoppingList = ShoppingList::factory()->create(['user_id' => $otherUser->id]);

        $response = $this->deleteJson('/api/shopping-lists/' . $shoppingList->id);

        $response->assertStatus(403);
    }

    /** @test */
    public function unauthenticated_users_cannot_access_shopping_list_endpoints()
    {
        Sanctum::actingAs(null); // Unauthenticate the user

        $response = $this->getJson('/api/shopping-lists');
        $response->assertStatus(401); // Unauthorized

        $response = $this->postJson('/api/shopping-lists', []);
        $response->assertStatus(401);

        // Test with a specific list (requires existing list)
        $shoppingList = ShoppingList::factory()->create(['user_id' => User::factory()->create()->id]);
        $response = $this->putJson('/api/shopping-lists/' . $shoppingList->id, []);
        $response->assertStatus(401);
    }
}
