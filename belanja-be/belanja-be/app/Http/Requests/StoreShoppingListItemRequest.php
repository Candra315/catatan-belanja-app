<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Support\Facades\Auth;

class StoreShoppingListItemRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        // Pastikan shopping list yang dituju adalah milik pengguna yang sedang login
        return $this->route('shopping_list')->user_id === Auth::id();
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, \Illuminate\Contracts\Validation\ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'quantity' => ['required', 'integer', 'min:1'],
            'price' => ['nullable', 'numeric', 'min:0'],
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
            // 'shopping_list_id' akan di-merge secara otomatis di controller karena ini nested resource
        ];
    }
}
