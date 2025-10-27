<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Support\Facades\Auth;

class StoreExpenseRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return Auth::check();
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, \Illuminate\Contracts\Validation\ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'description' => ['required', 'string', 'max:255'],
            'amount' => ['required', 'numeric', 'min:0'],
            'spent_at' => ['required', 'date'],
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
            'shopping_list_item_id' => [
                'nullable',
                'exists:shopping_list_items,id',
                function ($attribute, $value, $fail) {
                    // Opsional: Pastikan item belanja milik pengguna yang sedang login (lebih kompleks karena perlu join ke shopping_lists)
                    // Untuk kesederhanaan, validasi ini bisa dilewatkan jika item_id hanya untuk referensi
                    // Jika Anda ingin validasi ketat, Anda perlu menarik item_id dan memeriksa shopping_list_id-nya
                    if ($value) {
                         $item = \App\Models\ShoppingListItem::find($value);
                         if (!$item || $item->shoppingList->user_id !== Auth::id()) {
                             $fail('The selected shopping list item is invalid or does not belong to you.');
                         }
                    }
                },
            ],
        ];
    }

    /**
     * Prepare the data for validation.
     */
    protected function prepareForValidation(): void
    {
        $this->merge([
            'user_id' => Auth::id(),
        ]);
    }
}
