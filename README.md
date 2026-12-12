# Archipelago 64 · Vadi Industries

Juego multijugador de supervivencia y creación con estilo de 64 bits: islas, cuevas y planetas que nacen de una sola semilla.

## Para jugar (Windows)

1. Descarga el lanzador: [Archipelago64_lanzador.zip](https://github.com/VadiStark/archipegalo64/raw/main/Archipelago64_lanzador.zip)
2. Descomprímelo y abre `Archipelago64.exe`.
3. La primera vez descarga el juego. Después, cada vez que lo abres, se actualiza solo: el juego y también el lanzador.
4. En el menú escribe tu nombre y dale **JUGAR**.

## Qué hay aquí

| Archivo | Para qué |
|---|---|
| `version.json` | La versión actual, la dirección del servidor y las notas (lo lee el lanzador y el servidor) |
| `juego.pck` | El juego |
| `motor_windows.zip`, `motor_linux.zip` | El motor (se baja una sola vez) |
| `Archipelago64_lanzador.zip` | El lanzador para Windows |
| `lanzador.pck` | El lanzador nuevo: los lanzadores que ya están en las PCs lo bajan solos |
| `servidor/instalar.sh` | Instala el servidor en Ubuntu (AWS) y lo deja actualizándose solo |
| `servidor/actualizar.sh` | Lo que usa el servidor cada 2 minutos para bajar la versión nueva |

## Servidor (Ubuntu en AWS)

En la consola del servidor:

```
curl -fsSL https://raw.githubusercontent.com/VadiStark/archipegalo64/main/servidor/instalar.sh | sudo bash -s -- Vadi
```

El último dato es el dueño del mundo. El servidor usa el puerto UDP 24680.
