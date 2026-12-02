<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Franchise;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // User::factory(10)->create();

        $categories = ['Classic', 'Pixar', 'Princess', 'Cartoon'];

        foreach ($categories as $category) {
            Franchise::firstOrCreate(['name' => $category]);
        }
    }
}
