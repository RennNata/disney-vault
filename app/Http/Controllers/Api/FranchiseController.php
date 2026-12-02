<?php

namespace App\Http\Controllers\Api;

use App\Models\Franchise;
use Illuminate\Http\Request;
use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\Storage;

class FranchiseController extends Controller
{
    public function index()
    {
        // $franchises = Franchise::where('user_id', Auth::id())->get();
        $franchises = Franchise::with('disneyChars')->get();
        
        return response()->json([
            'success' => true,
            'message' => 'List Data Franchise',
            'data'    => $franchises
        ], 200);
    }

    public function store(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
        ]);

        $franchise = Franchise::create([
            'name' => $request->name,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Franchise Berhasil Disimpan',
            'data'    => $franchise
        ], 201);
    }

    public function show($id)
    {
        $franchise = Franchise::with('disneyChars')->find($id);

        if (!$franchise) {
            return response()->json([
                'success' => false,
                'message' => 'Franchise Tidak Ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail Franchise',
            'data'    => $franchise
        ], 200);
    }

    public function update(Request $request, $id)
    {
        $franchise = Franchise::find($id);

        if (!$franchise) {
            return response()->json([
                'success' => false,
                'message' => 'Franchise Tidak Ditemukan'
            ], 404);
        }

        $request->validate([
            'name' => 'required|string|max:255',
        ]);

        $franchise->update([
            'name' => $request->name,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Franchise Berhasil Diupdate',
            'data'    => $franchise
        ], 200);
    }
    
    public function destroy($id)
    {
        $franchise = Franchise::find($id);

        if (!$franchise) {
            return response()->json([
                'success' => false,
                'message' => 'Franchise Tidak Ditemukan'
            ], 404);
        }

        $franchise->delete();

        return response()->json([
            'success' => true,
            'message' => 'Franchise Berhasil Dihapus'
        ], 200);
    }
}