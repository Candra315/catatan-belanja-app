<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Tests\TestCase;
use App\Models\User;
use App\Models\Reminder;
use App\Models\ShoppingList;
use Laravel\Sanctum\Sanctum;
use Illuminate\Support\Carbon;

class ReminderApiTest extends TestCase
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
    public function a_user_can_create_a_reminder()
    {
        $shoppingList = ShoppingList::factory()->create(['user_id' => $this->user->id]);
        $remindAt = Carbon::now()->addDay()->format('Y-m-d H:i:s');

        $response = $this->postJson('/api/reminders', [
            'title' => 'Bayar Listrik',
            'description' => 'Jangan lupa bayar tagihan listrik bulanan',
            'remind_at' => $remindAt,
            'shopping_list_id' => $shoppingList->id,
        ]);

        $response->assertStatus(201)
                 ->assertJson([
                     'title' => 'Bayar Listrik',
                     'user_id' => $this->user->id,
                     'shopping_list_id' => $shoppingList->id,
                 ]);

        $this->assertDatabaseHas('reminders', [
            'title' => 'Bayar Listrik',
            'user_id' => $this->user->id,
        ]);
    }

    /** @test */
    public function reminder_title_and_remind_at_are_required()
    {
        $response = $this->postJson('/api/reminders', [
            'description' => 'Test',
        ]);

        $response->assertStatus(422)
                 ->assertJsonValidationErrors(['title', 'remind_at']);
    }

    /** @test */
    public function remind_at_must_be_a_future_date()
    {
        $response = $this->postJson('/api/reminders', [
            'title' => 'Test',
            'remind_at' => Carbon::now()->subDay()->format('Y-m-d H:i:s'), // Tanggal di masa lalu
        ]);

        $response->assertStatus(422)
                 ->assertJsonValidationErrors(['remind_at']);
    }

    /** @test */
    public function a_user_can_view_their_reminders()
    {
        Reminder::factory()->create(['user_id' => $this->user->id, 'title' => 'Reminder A']);
        Reminder::factory()->create(['user_id' => $this->user->id, 'title' => 'Reminder B']);
        Reminder::factory()->create(['user_id' => User::factory()->create()->id, 'title' => 'Reminder Orang Lain']);

        $response = $this->getJson('/api/reminders');

        $response->assertStatus(200)
                 ->assertJsonCount(2, 'data')
                 ->assertJsonFragment(['title' => 'Reminder A'])
                 ->assertJsonFragment(['title' => 'Reminder B'])
                 ->assertJsonMissing(['title' => 'Reminder Orang Lain']);
    }

    /** @test */
    public function a_user_can_view_a_specific_reminder()
    {
        $reminder = Reminder::factory()->create(['user_id' => $this->user->id, 'title' => 'Meeting Pagi']);

        $response = $this->getJson('/api/reminders/' . $reminder->id);

        $response->assertStatus(200)
                 ->assertJson([
                     'title' => 'Meeting Pagi',
                 ]);
    }

    /** @test */
    public function a_user_cannot_view_another_users_reminder()
    {
        $otherUser = User::factory()->create();
        $reminder = Reminder::factory()->create(['user_id' => $otherUser->id]);

        $response = $this->getJson('/api/reminders/' . $reminder->id);

        $response->assertStatus(403);
    }

    /** @test */
    public function a_user_can_update_their_reminder()
    {
        $reminder = Reminder::factory()->create(['user_id' => $this->user->id, 'title' => 'Reminder Lama']);
        $newRemindAt = Carbon::now()->addDays(2)->format('Y-m-d H:i:s');

        $response = $this->putJson('/api/reminders/' . $reminder->id, [
            'title' => 'Reminder Baru',
            'remind_at' => $newRemindAt,
            'fired' => true,
        ]);

        $response->assertStatus(200)
                 ->assertJson([
                     'title' => 'Reminder Baru',
                     'fired' => true,
                 ]);

        $this->assertDatabaseHas('reminders', [
            'id' => $reminder->id,
            'title' => 'Reminder Baru',
            'fired' => true,
        ]);
    }

    /** @test */
    public function a_user_can_fire_their_reminder()
    {
        $reminder = Reminder::factory()->create(['user_id' => $this->user->id, 'fired' => false]);

        $response = $this->putJson('/api/reminders/' . $reminder->id . '/fire');

        $response->assertStatus(200)
                 ->assertJson([
                     'fired' => true,
                 ]);

        $this->assertDatabaseHas('reminders', [
            'id' => $reminder->id,
            'fired' => true,
        ]);
    }

    /** @test */
    public function a_user_cannot_update_another_users_reminder()
    {
        $otherUser = User::factory()->create();
        $reminder = Reminder::factory()->create(['user_id' => $otherUser->id]);

        $response = $this->putJson('/api/reminders/' . $reminder->id, [
            'title' => 'Coba Update',
        ]);

        $response->assertStatus(403);
    }

    /** @test */
    public function a_user_can_delete_their_reminder()
    {
        $reminder = Reminder::factory()->create(['user_id' => $this->user->id]);

        $response = $this->deleteJson('/api/reminders/' . $reminder->id);

        $response->assertStatus(204);

        $this->assertDatabaseMissing('reminders', [
            'id' => $reminder->id,
        ]);
    }

    /** @test */
    public function a_user_cannot_delete_another_users_reminder()
    {
        $otherUser = User::factory()->create();
        $reminder = Reminder::factory()->create(['user_id' => $otherUser->id]);

        $response = $this->deleteJson('/api/reminders/' . $reminder->id);

        $response->assertStatus(403);
    }
}
