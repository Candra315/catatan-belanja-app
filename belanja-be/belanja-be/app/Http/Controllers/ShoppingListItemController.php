<?php

namespace App\Http\Controllers;

use App\Models\ShoppingListItem;
use App\Models\ShoppingList;
use App\Models\Expense;
use App\Http\Requests\StoreShoppingListItemRequest;
use App\Http\Requests\UpdateShoppingListItemRequest;
use App\Http\Requests\PurchaseShoppingListItemRequest;
use App\Http\Resources\ShoppingListItemResource;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Carbon;

class ShoppingListItemController extends Controller
{
    /**
     * Display a listing of the resource for a specific shopping list.
     */
    public function index(ShoppingList $shoppingList)
    {
        if ($shoppingList->user_id !== Auth::id()) {
            abort(403, 'Unauthorized');
        }
        return ShoppingListItemResource::collection($shoppingList->items()->with('category')->get());
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(StoreShoppingListItemRequest $request, ShoppingList $shoppingList)
    {
        if ($shoppingList->user_id !== Auth::id()) {
            abort(403, 'Unauthorized');
        }

        $item = $shoppingList->items()->create($request->validated());
        return new ShoppingListItemResource($item);
    }

    /**
     * Display the specified resource.
     */
    public function show(ShoppingList $shoppingList, ShoppingListItem $shoppingListItem)
    {
        if ($shoppingList->user_id !== Auth::id() || $shoppingListItem->shopping_list_id !== $shoppingList->id) {
            abort(403, 'Unauthorized');
        }
        return new ShoppingListItemResource($shoppingListItem->load('category'));
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(UpdateShoppingListItemRequest $request, ShoppingList $shoppingList, ShoppingListItem $shoppingListItem)
    {
        if ($shoppingList->user_id !== Auth::id() || $shoppingListItem->shopping_list_id !== $shoppingList->id) {
            abort(403, 'Unauthorized');
        }
        $shoppingListItem->update($request->validated());
        return new ShoppingListItemResource($shoppingListItem);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(ShoppingList $shoppingList, ShoppingListItem $shoppingListItem)
    {
        if ($shoppingList->user_id !== Auth::id() || $shoppingListItem->shopping_list_id !== $shoppingList->id) {
            abort(403, 'Unauthorized');
        }
        $shoppingListItem->delete();
        return response()->noContent();
    }

    /**
     * Mark an item as purchased and create an expense.
     */
    public function purchase(PurchaseShoppingListItemRequest $request, ShoppingListItem $shoppingListItem)
    {
        if ($shoppingListItem->shoppingList->user_id !== Auth::id()) {
            abort(403, 'Unauthorized');
        }

        $shoppingListItem->update([
            'purchased' => true,
            'actual_price' => $request->actual_price,
        ]);

        // Secara otomatis membuat entri di tabel expenses
        Expense::create([
            'user_id' => Auth::id(),
            'shopping_list_item_id' => $shoppingListItem->id,
            'category_id' => $shoppingListItem->category_id,
            'description' => 'Pembelian ' . $shoppingListItem->name . ' (Daftar Belanja: ' . $shoppingListItem->shoppingList->name . ')',
            'amount' => $request->actual_price,
            'spent_at' => Carbon::now(),
        ]);

        return new ShoppingListItemResource($shoppingListItem);
    }
}
