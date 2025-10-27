<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Tests\TestCase;
use App\Models\User;
use App\Models\Category;
use Laravel\Sanctum\Sanctum;

class CategoryApiTest extends TestCase
{
    use RefreshDatabase; // Membersihkan database setelah setiap test

    protected function setUp(): void
    {
        parent::setUp();
        // Setup autentikasi untuk semua test
        Sanctum::actingAs(User::factory()->create());
    }

    /** @test */
    public function a_user_can_create_a_category()
    {
        $response = $this->postJson('/api/categories', [
            'name' => 'Belanja Dapur',
            'description' => 'Kebutuhan sehari-hari dapur',
        ]);

        $response->assertStatus(201)
                 ->assertJson([
                     'name' => 'Belanja Dapur',
                 ]);

        $this->assertDatabaseHas('categories', [
            'name' => 'Belanja Dapur',
            'user_id' => auth()->id(),
        ]);
    }

    /** @test */
    public function a_user_can_view_their_categories()
    {
        $user = auth()->user();
        Category::factory()->create(['user_id' => $user->id, 'name' => 'Pribadi']);
        Category::factory()->create(['user_id' => $user->id, 'name' => 'Kantor']);
        Category::factory()->create(['user_id' => User::factory()->create()->id, 'name' => 'Kategori Orang Lain']);

        $response = $this->getJson('/api/categories');

        $response->assertStatus(200)
                 ->assertJsonCount(2, 'data')
                 ->assertJsonFragment(['name' => 'Pribadi'])
                 ->assertJsonFragment(['name' => 'Kantor'])
                 ->assertJsonMissing(['name' => 'Kategori Orang Lain']);
    }

    /** @test */
    public function a_user_can_update_their_category()
    {
        $user = auth()->user();
        $category = Category::factory()->create(['user_id' => $user->id, 'name' => 'Lama']);

        $response = $this->putJson('/api/categories/' . $category->id, [
            'name' => 'Baru',
            'description' => 'Deskripsi Baru',
        ]);

        $response->assertStatus(200)
                 ->assertJson([
                     'name' => 'Baru',
                     'description' => 'Deskripsi Baru',
                 ]);

        $this->assertDatabaseHas('categories', [
            'id' => $category->id,
            'name' => 'Baru',
        ]);
    }

    /** @test */
    public function a_user_cannot_update_another_users_category()
    {
        $otherUser = User::factory()->create();
        $category = Category::factory()->create(['user_id' => $otherUser->id, 'name' => 'Kategori Orang Lain']);

        $response = $this->putJson('/api/categories/' . $category->id, [
            'name' => 'Coba Update',
        ]);

        $response->assertStatus(403); // Unauthorized
    }

    /** @test */
    public function a_user_can_delete_their_category()
    {
        $user = auth()->user();
        $category = Category::factory()->create(['user_id' => $user->id, 'name' => 'Untuk Dihapus']);

        $response = $this->deleteJson('/api/categories/' . $category->id);

        $response->assertStatus(204); // No Content

        $this->assertDatabaseMissing('categories', [
            'id' => $category->id,
        ]);
    }

    /** @test */
    public function category_name_must_be_unique_per_user()
    {
        $user = auth()->user();
        Category::factory()->create(['user_id' => $user->id, 'name' => 'Existing Category']);

        $response = $this->postJson('/api/categories', [
            'name' => 'Existing Category', // Nama duplikat untuk user yang sama
            'description' => 'Test',
        ]);

        $response->assertStatus(422) // Unprocessable Entity (Validation Error)
                 ->assertJsonValidationErrors(['name']);

        // Pastikan user lain bisa membuat kategori dengan nama yang sama
        Sanctum::actingAs(User::factory()->create());
        $responseOtherUser = $this->postJson('/api/categories', [
            'name' => 'Existing Category',
            'description' => 'Test dari user lain',
        ]);
        $responseOtherUser->assertStatus(201);
    }
}
