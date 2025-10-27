<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ShoppingListResource extends JsonResource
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
            'name' => $this->name,
            'description' => $this->description,
            'completed' => $this->completed,
            'user_id' => $this->user_id,
            'items' => ShoppingListItemResource::collection($this->whenLoaded('items')), // Memuat items jika diperlukan
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
