<?php

namespace App\Http\Controllers;

use App\Models\Expense;
use App\Http\Requests\StoreExpenseRequest;
use App\Http\Requests\UpdateExpenseRequest;
use App\Http\Resources\ExpenseResource;
use Illuminate\Support\Facades\Auth;
use Illuminate\Http\Request;

class ExpenseController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $expenses = Auth::user()->expenses()->with('category')->latest()->get();
        return ExpenseResource::collection($expenses);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(StoreExpenseRequest $request)
    {
        $expense = Auth::user()->expenses()->create($request->validated());
        return new ExpenseResource($expense);
    }

    /**
     * Display the specified resource.
     */
    public function show(Expense $expense)
    {
        if ($expense->user_id !== Auth::id()) {
            abort(403, 'Unauthorized');
        }
        return new ExpenseResource($expense->load('category'));
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(UpdateExpenseRequest $request, Expense $expense)
    {
        if ($expense->user_id !== Auth::id()) {
            abort(403, 'Unauthorized');
        }
        $expense->update($request->validated());
        return new ExpenseResource($expense);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Expense $expense)
    {
        if ($expense->user_id !== Auth::id()) {
            abort(403, 'Unauthorized');
        }
        $expense->delete();
        return response()->noContent();
    }

    /**
     * Generate a summary of expenses.
     */
    public function summary(Request $request)
    {
        $query = Auth::user()->expenses();

        // Filter by date range
        if ($request->has('start_date')) {
            $query->whereDate('spent_at', '>=', $request->start_date);
        }
        if ($request->has('end_date')) {
            $query->whereDate('spent_at', '<=', $request->end_date);
        }

        // Group by category for summary
        $summary = $query->selectRaw('categories.name as category_name, SUM(expenses.amount) as total_amount')
                         ->leftJoin('categories', 'expenses.category_id', '=', 'categories.id')
                         ->groupBy('categories.name')
                         ->get();

        $totalOverall = $query->sum('amount');

        return response()->json([
            'summary_by_category' => $summary,
            'total_overall' => $totalOverall,
        ]);
    }
}
