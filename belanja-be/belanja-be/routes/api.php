<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\CategoryController;
use App\Http\Controllers\ShoppingListController;
use App\Http\Controllers\ShoppingListItemController;
use App\Http\Controllers\ReminderController;
use App\Http\Controllers\ExpenseController;
use App\Http\Controllers\UserController;

// Auth routes (public)
Route::post('/users/register', [UserController::class, 'store']);
Route::post('/users/login', [UserController::class, 'login']);

Route::middleware(['auth:sanctum'])->group(function () {
    Route::get('/user', function (Request $request) {
        return $request->user();
    });

    // Logout (protected)
    Route::post('/users/logout', [UserController::class, 'logout']);

    // API Resources
    Route::apiResource('categories', CategoryController::class);
    Route::apiResource('shopping-lists', ShoppingListController::class);
    Route::apiResource('reminders', ReminderController::class);
    Route::apiResource('expenses', ExpenseController::class);

    // Custom Routes for Shopping Lists
    Route::put('shopping-lists/{shopping_list}/complete', [ShoppingListController::class, 'complete']);

    // Nested Resource for Shopping List Items
    Route::apiResource('shopping-lists.items', ShoppingListItemController::class)->except(['index', 'store', 'show', 'update', 'destroy']);
    Route::get('shopping-lists/{shopping_list}/items', [ShoppingListItemController::class, 'index']);
    Route::post('shopping-lists/{shopping_list}/items', [ShoppingListItemController::class, 'store']);
    Route::get('shopping-lists/{shopping_list}/items/{shopping_list_item}', [ShoppingListItemController::class, 'show']);
    Route::put('shopping-lists/{shopping_list}/items/{shopping_list_item}', [ShoppingListItemController::class, 'update']);
    Route::delete('shopping-lists/{shopping_list}/items/{shopping_list_item}', [ShoppingListItemController::class, 'destroy']);

    // Custom Route for Purchasing Shopping List Items
    Route::put('shopping-list-items/{shopping_list_item}/purchase', [ShoppingListItemController::class, 'purchase']);

    // Custom Route for Firing Reminders
    Route::put('reminders/{reminder}/fire', [ReminderController::class, 'fire']);

    // Custom Route for Expense Summary
    Route::get('expenses/summary', [ExpenseController::class, 'summary']);
});
