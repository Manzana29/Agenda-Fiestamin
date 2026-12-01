#!/usr/bin/env bash
# Pone el ícono, los colores, la pantalla de inicio y los permisos de avisos
# en el proyecto Android que crea Capacitor.
set -e
RES=android/app/src/main/res
MAN=android/app/src/main/AndroidManifest.xml

# Íconos de la app
for d in "$RES"/mipmap-*dpi; do
  cp recursos/icono.png "$d/ic_launcher.png"
  cp recursos/icono.png "$d/ic_launcher_round.png"
  cp recursos/icono-frente.png "$d/ic_launcher_foreground.png"
done
for f in $(grep -rl 'name="ic_launcher_background"' "$RES/values" 2>/dev/null); do
  sed -i -E 's#(<color name="ic_launcher_background">)[^<]*#\1\#070B17#' "$f"
done

# Ícono pequeño de los avisos
mkdir -p "$RES/drawable"
cp recursos/ic_stat_agenda.png "$RES/drawable/ic_stat_agenda.png"

# Colores de la barra superior
for f in $(grep -rl 'colorPrimary' "$RES/values" 2>/dev/null); do
  sed -i -E 's#(<color name="colorPrimary">)[^<]*#\1\#070B17#; s#(<color name="colorPrimaryDark">)[^<]*#\1\#070B17#; s#(<color name="colorAccent">)[^<]*#\1\#4FD6EE#' "$f"
done

# Pantalla de inicio oscura con el logo
find "$RES" -name 'splash.png' -delete
cp recursos/splash_logo.png "$RES/drawable/splash_logo.png"
cat > "$RES/drawable/splash.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item><color android:color="#070B17" /></item>
    <item><bitmap android:gravity="center" android:src="@drawable/splash_logo" /></item>
</layer-list>
XML
if grep -q 'parent="Theme.SplashScreen"' "$RES/values/styles.xml" 2>/dev/null; then
  sed -i 's#\(<style name="AppTheme.NoActionBarLaunch"[^>]*>\)#\1\n        <item name="windowSplashScreenBackground">\#070B17</item>#' "$RES/values/styles.xml"
fi

# Permisos para los avisos
for p in POST_NOTIFICATIONS SCHEDULE_EXACT_ALARM RECEIVE_BOOT_COMPLETED; do
  grep -q "android.permission.$p\"" "$MAN" || sed -i "s#</manifest>#    <uses-permission android:name=\"android.permission.$p\" />\n</manifest>#" "$MAN"
done

# Número de versión (sube solo en cada compilación)
N="${GITHUB_RUN_NUMBER:-1}"
sed -i -E "s/versionCode [0-9]+/versionCode $N/; s/versionName \"[^\"]*\"/versionName \"1.$N\"/" android/app/build.gradle

echo "Proyecto Android personalizado (versión 1.$N)"
