<?php

use App\Models\Lugar;
use Illuminate\Database\Migrations\Migration;

return new class extends Migration
{
    /**
     * Las fotos de los planos miden 1024 × 1024. El editor usaba 1000 × 700
     * con preserveAspectRatio "meet", así que el mapa quedaba con bandas
     * vacías y las secciones no coincidían con las calles.
     */
    public function up(): void
    {
        foreach (Lugar::with(['secciones.puestos'])->get() as $lugar) {
            if ((int) $lugar->ancho === 1024 && (int) $lugar->alto === 1024) {
                continue;
            }

            $sx = 1024 / max(1, (int) $lugar->ancho);
            $sy = 1024 / max(1, (int) $lugar->alto);

            $lugar->update(['ancho' => 1024, 'alto' => 1024]);

            foreach ($lugar->secciones as $seccion) {
                $seccion->update([
                    'x' => (int) round($seccion->x * $sx),
                    'y' => (int) round($seccion->y * $sy),
                    'ancho' => (int) round($seccion->ancho * $sx),
                    'alto' => (int) round($seccion->alto * $sy),
                ]);

                foreach ($seccion->puestos as $puesto) {
                    $puesto->update([
                        'x' => (int) round($puesto->x * $sx),
                        'y' => (int) round($puesto->y * $sy),
                    ]);
                }
            }
        }
    }
};
