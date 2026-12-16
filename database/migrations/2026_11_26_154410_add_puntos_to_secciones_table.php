<?php

use App\Models\Puesto;
use App\Models\Seccion;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * El coordinador dibuja las secciones (rectángulo o trazo a dedo).
     * El plano arranca limpio: se quitan las secciones y mesas de prueba
     * que no tienen inscripciones.
     */
    public function up(): void
    {
        Schema::table('secciones', function (Blueprint $table) {
            $table->json('puntos')->nullable()->after('alto');
        });

        Puesto::query()
            ->whereDoesntHave('inscripciones')
            ->delete();

        Seccion::query()
            ->whereDoesntHave('puestos')
            ->delete();
    }

    public function down(): void
    {
        Schema::table('secciones', function (Blueprint $table) {
            $table->dropColumn('puntos');
        });
    }
};
