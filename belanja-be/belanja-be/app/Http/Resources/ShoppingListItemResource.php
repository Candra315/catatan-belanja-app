<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ShoppingListItemResource extends JsonResource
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
            'shopping_list_id' => $this->shopping_list_id,
            'category_id' => $this->category_id,
            'name' => $this->name,
            'quantity' => $this->quantity,
            'price' => $this->price,
            'actual_price' => $this->actual_price,
            'purchased' => $this->purchased,
            'category' => new CategoryResource($this->whenLoaded('category')), // Memuat kategori jika diperlukan
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
