<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ReminderResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'shopping_list_id' => $this->shopping_list_id,
            'title' => $this->title,
            'description' => $this->description,
            'remind_at' => $this->remind_at ? $this->remind_at->format('Y-m-d H:i:s') : null,
            'fired' => $this->fired,
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
