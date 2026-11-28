<?php

namespace Database\Seeders;

use App\Models\Lugar;
use Illuminate\Database\Seeder;

class LugarSeeder extends Seeder
{
    /**
     * Lugares con el plano de fondo (RF-19). El coordinador dibuja las
     * secciones al organizar cada evento; el seeder no carga una grilla previa.
     */
    private const LUGARES = [
        'plaza-central' => 'Plaza Central',
        'pulmon-verde' => 'Pulmón Verde',
        'virgen-del-valle' => 'Virgen del Valle',
    ];

    public function run(): void
    {
        foreach (self::LUGARES as $slug => $nombre) {
            Lugar::updateOrCreate(['slug' => $slug], [
                'nombre' => $nombre,
                'ancho' => 1024,
                'alto' => 1024,
            ]);
        }
    }
}
