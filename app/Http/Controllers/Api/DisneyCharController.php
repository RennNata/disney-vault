<?php

namespace App\Http\Controllers\Api;

use App\Models\DisneyChar;
use Illuminate\Http\Request;
use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Auth;

class DisneyCharController extends Controller
{
    public function index()
    {
        $chars = DisneyChar::where('user_id', Auth::id())->get();
        return response()->json($chars);
    }

    public function store(Request $request)
    {
        $request->validate([
            'franchise_id' => 'required|exists:franchises,id',
            'name'         => 'required|string|max:255',
            'image'        => 'required|string',
            'origin_film'  => 'required|string|max:255',
            'notes'        => 'nullable|string',
        ]);

        $imagePath = null;
        
        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('disney_chars', 'public');
        }

        $disneyChar = DisneyChar::create([
            'user_id'      => Auth::id(),
            'franchise_id' => $request->franchise_id,
            'name'         => $request->name,
            'image'        => $request->image,
            'origin_film'  => $request->origin_film,
            'notes'        => $request->notes,
        ]);

        return response()->json([
            'message' => 'Karakter Disney berhasil ditambahkan',
            'data'    => $disneyChar
        ], 201);
    }

    public function show(DisneyChar $disneyChar)
    {
        return response()->json($disneyChar->load('franchise'));
    }

    public function update(Request $request, DisneyChar $disneyChar)
    {
        $request->validate([
            'franchise_id' => 'required|exists:franchises,id',
            'name'         => 'required|string|max:255',
            'image'        => 'nullable|string',
            'origin_film'  => 'required|string|max:255',
            'notes'        => 'nullable|string',
        ]);

        $imagePath = $disneyChar->image;

        if ($request->hasFile('image')) {
            if ($disneyChar->image && Storage::disk('public')->exists($disneyChar->image)) {
                Storage::disk('public')->delete($disneyChar->image);
            }
            
            $imagePath = $request->file('image')->store('disney_chars', 'public');
        } 

        $disneyChar->update([
            'user_id'      => auth()->id(),
            'franchise_id' => $request->franchise_id,
            'name'         => $request->name,
            'image'        => $imagePath,
            'origin_film'  => $request->origin_film,
            'notes'        => $request->notes,
        ]);

        return response()->json([
            'message' => 'Karakter Disney berhasil diperbarui',
            'data'    => $disneyChar
        ]);
    }

    public function destroy(DisneyChar $disneyChar)
    {
        // if ($disneyChar->image && Storage::disk('public')->exists($disneyChar->image)) {
        //     Storage::disk('public')->delete($disneyChar->image);
        // }

        $disneyChar->delete();

        return response()->json([
            'message' => 'Karakter Disney berhasil dihapus'
        ]);
    }
}