<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Support\Facades\Auth;

class UpdateReminderRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        // Pastikan reminder milik pengguna yang sedang login
        return $this->route('reminder')->user_id === Auth::id();
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, \Illuminate\Contracts\Validation\ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'title' => ['sometimes', 'required', 'string', 'max:255'],
            'description' => ['nullable', 'string', 'max:1000'],
            'remind_at' => ['sometimes', 'required', 'date', 'after_or_equal:now'],
            'fired' => ['sometimes', 'boolean'],
            'shopping_list_id' => [
                'nullable',
                'exists:shopping_lists,id',
                function ($attribute, $value, $fail) {
                    // Pastikan shopping list yang dipilih milik pengguna yang sedang login
                    if ($value && !Auth::user()->shoppingLists()->where('id', $value)->exists()) {
                        $fail('The selected shopping list is invalid or does not belong to you.');
                    }
                },
            ],
        ];
    }
}
