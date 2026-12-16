<?php

use App\Models\Inscripcion;
use App\Models\Puesto;
use App\Models\Seccion;
use Illuminate\Database\Migrations\Migration;

return new class extends Migration
{
    /**
     * Los planos quedan solo con la foto del lugar: el coordinador dibuja
     * secciones y mesas al organizar cada evento.
     */
    public function up(): void
    {
        Inscripcion::query()->update(['puesto_id' => null]);
        Puesto::query()->delete();
        Seccion::query()->delete();
    }
};
