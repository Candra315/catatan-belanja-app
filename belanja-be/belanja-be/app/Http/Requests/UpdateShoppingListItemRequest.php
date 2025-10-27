<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Support\Facades\Auth;

class UpdateShoppingListItemRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        // Pastikan item dan shopping list induknya adalah milik pengguna yang sedang login
        return $this->route('shopping_list_item')->shoppingList->user_id === Auth::id();
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, \Illuminate\Contracts\Validation\ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'name' => ['sometimes', 'required', 'string', 'max:255'],
            'quantity' => ['sometimes', 'required', 'integer', 'min:1'],
            'price' => ['nullable', 'numeric', 'min:0'],
            'actual_price' => ['nullable', 'numeric', 'min:0'],
            'purchased' => ['sometimes', 'boolean'],
            'category_id' => [
                'nullable',
                'exists:categories,id',
                function ($attribute, $value, $fail) {
                    // Pastikan kategori yang dipilih milik pengguna yang sedang login
                    if ($value && !Auth::user()->categories()->where('id', $value)->exists()) {
                        $fail('The selected category is invalid or does not belong to you.');
                    }
                },
            ],
        ];
    }
}
