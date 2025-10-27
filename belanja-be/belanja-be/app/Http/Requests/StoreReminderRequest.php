<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Support\Facades\Auth;

class StoreReminderRequest extends FormRequest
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
            'title' => ['required', 'string', 'max:255'],
            'description' => ['nullable', 'string', 'max:1000'],
            'remind_at' => ['required', 'date', 'after_or_equal:now'],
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
