# Kalcou 🏋️‍♂️

**Aplicación móvil de fitness y nutrición — offline-first, con estimación de platos por IA.**

---

## Stack técnico

| Capa | Tecnología |
|------|-----------|
| UI | Flutter 3.x + Material 3 |
| Estado | Riverpod 2 + AsyncNotifier |
| Base de datos local | Isar 3 (offline-first) |
| IA | OpenAI GPT-4o Vision / Gemini |
| Navegación | GoRouter 13 |
| Generación de código | build_runner + riverpod_generator + isar_generator |

---

## Configuración inicial

### 1. Instalar dependencias

```bash
flutter pub get
```

### 2. Generar código (Isar + Riverpod + Freezed)

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 3. Configurar API key de OpenAI

Pasa la key en tiempo de compilación con `--dart-define`:

```bash
flutter run --dart-define=OPENAI_API_KEY=sk-...
```

O usa un archivo `.env` con el paquete `flutter_dotenv` (recomendado para producción).

---

## Arquitectura

```
lib/
├── core/               # Servicios transversales (Isar, router, tema)
├── features/
│   ├── nutrition/      # Tracker de macros y calorías
│   ├── ai_estimation/  # Estimador de platos con IA (flujo efímero)
│   ├── goals/          # Gestión de fases: déficit / mantenimiento / volumen
│   └── workouts/       # Rutinas y registro de entrenamientos
└── shared/             # Widgets y providers compartidos
```

**Feature-First**: cada feature es autónoma con sus propias capas `data/`, `domain/` y `presentation/`.

---

## Principios de diseño

### Offline-First
Toda la información del usuario (logs diarios, rutinas, objetivos) reside en **Isar**, una base de datos local de alto rendimiento. No hay servidor propio.

### Imagen efímera (Privacy by Design)
Las fotos de platos **nunca se escriben a disco**. El flujo es:
1. `image_picker` → `Uint8List` en RAM
2. Envío directo a la API de IA como base64
3. Los bytes se liberan inmediatamente tras recibir la respuesta
4. El GC de Dart los recolecta

### Validación humana obligatoria
La IA nunca guarda datos directamente. Siempre pasa por `EstimationValidationScreen` donde el usuario puede editar cada macro antes de confirmar.

---

## Flujo de estimación IA

```
CameraCaptureScreen
    │  Uint8List (RAM only)
    ▼
EstimationNotifier.estimateFromImage()
    │  POST multipart → OpenAI Vision
    │  bytes = null  (imagen descartada)
    ▼
EstimationValidationScreen
    │  Usuario edita macros si es necesario
    ▼
NutritionRepository.addFromEstimation()
    │  Guarda FoodItem + FoodEntry en Isar
    ▼
DailyLog actualizado → UI reactiva
```

---

## Plantillas de rutinas incluidas

- **Upper A** — Press banca, Remo con barra, Press militar, Curl bíceps, Tríceps
- **Lower A** — Sentadilla, Peso muerto rumano, Prensa, Curl femoral, Elevación de talones

Más plantillas (PPL, Full Body) se pueden añadir en `WorkoutRoutine` siguiendo el mismo patrón factory.

---

## Comandos útiles

```bash
# Ejecutar en debug
flutter run --dart-define=OPENAI_API_KEY=sk-...

# Build release Android
flutter build apk --release --dart-define=OPENAI_API_KEY=sk-...

# Build release iOS
flutter build ipa --release --dart-define=OPENAI_API_KEY=sk-...

# Regenerar código tras cambiar modelos
dart run build_runner build --delete-conflicting-outputs

# Linting
flutter analyze
```

---

## Próximos pasos sugeridos

- [ ] Añadir gráficas de progreso semanal con `fl_chart`
- [ ] Widget de resumen en la pantalla principal con macros en anillo
- [ ] Exportar CSV de logs diarios
- [ ] Soporte para escáner de código de barras (Open Food Facts API)
- [ ] Notificaciones locales para recordatorio de registro
- [ ] Tests unitarios para `NutritionRepository` y `EstimationNotifier`
