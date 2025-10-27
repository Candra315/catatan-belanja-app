<?php

namespace App\Http\Controllers;

use App\Models\ShoppingList;
use App\Http\Requests\StoreShoppingListRequest;
use App\Http\Requests\UpdateShoppingListRequest;
use App\Http\Resources\ShoppingListResource;
use Illuminate\Support\Facades\Auth;

class ShoppingListController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $shoppingLists = Auth::user()->shoppingLists()->with('items')->latest()->get();
        return ShoppingListResource::collection($shoppingLists);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(StoreShoppingListRequest $request)
    {
        $shoppingList = Auth::user()->shoppingLists()->create($request->validated());
        return new ShoppingListResource($shoppingList);
    }

    /**
     * Display the specified resource.
     */
    public function show(ShoppingList $shoppingList)
    {
        if ($shoppingList->user_id !== Auth::id()) {
            abort(403, 'Unauthorized');
        }
        return new ShoppingListResource($shoppingList->load('items')); // Memuat item saat show
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(UpdateShoppingListRequest $request, ShoppingList $shoppingList)
    {
        if ($shoppingList->user_id !== Auth::id()) {
            abort(403, 'Unauthorized');
        }
        $shoppingList->update($request->validated());
        return new ShoppingListResource($shoppingList);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(ShoppingList $shoppingList)
    {
        if ($shoppingList->user_id !== Auth::id()) {
            abort(403, 'Unauthorized');
        }
        $shoppingList->delete();
        return response()->noContent();
    }

    /**
     * Mark the specified shopping list as complete.
     */
    public function complete(ShoppingList $shoppingList)
    {
        if ($shoppingList->user_id !== Auth::id()) {
            abort(403, 'Unauthorized');
        }
        $shoppingList->update(['completed' => true]);
        return new ShoppingListResource($shoppingList);
    }
}
