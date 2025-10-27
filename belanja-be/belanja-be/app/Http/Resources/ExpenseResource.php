<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ExpenseResource extends JsonResource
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
            'shopping_list_item_id' => $this->shopping_list_item_id,
            'category_id' => $this->category_id,
            'description' => $this->description,
            'amount' => $this->amount,
            'spent_at' => $this->spent_at ? $this->spent_at->format('Y-m-d H:i:s') : null,
            'category' => new CategoryResource($this->whenLoaded('category')), // Memuat kategori jika diperlukan
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
