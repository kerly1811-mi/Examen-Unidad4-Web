# Examen práctico · Flutter y Docker · CampusTareas

**Estudiante:** Chicaiza Llerena Kerly Mishelle
**Variante:** 2
**Puerto publicado:** 8081

## Levantar el backend

```powershell
$env:PUERTO="8081"
docker compose up -d --build
curl.exe -s http://localhost:8081/v1/tareas
```

## Ejecutar la app

```powershell
cd app
flutter create --platforms=android --project-name campustareas_app --org ec.edu.campus .
flutter pub get
flutter test
flutter run --dart-define=API_URL=http://10.0.2.2:8081
```

Con teléfono físico, use la IP del computador en la red local en lugar de `10.0.2.2`.

## Persistencia

Se creó una tarea con `curl -X POST`, se ejecutó `docker compose down` y luego `docker compose up -d`.
La tarea siguió en la lista porque los datos viven en el volumen `datos_chicaiza`.
Las salidas están en `evidencias/parte1.txt`.