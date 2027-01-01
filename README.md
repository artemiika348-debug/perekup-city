# Перекуп: большой город

Офлайн-игра про покупку, проверку, ремонт и перепродажу автомобилей. Сделана на HTML/CSS/JavaScript и упаковывается в Android через Capacitor.

## Запуск в браузере
Откройте `www/index.html` или запустите любой статический HTTP-сервер в корне проекта.

## Android
Требуются Node.js 20+, Android SDK и JDK 17.

```bash
npm install
npx cap add android
npx cap sync android
cd android
./gradlew assembleDebug
```

APK появится в `android/app/build/outputs/apk/debug/app-debug.apk`.

## GitHub Actions
Workflow **Android APK** запускается при push в ветку `godot-4-prototype` или вручную через Actions. Он проверяет JavaScript, запускает тесты, собирает Android-приложение через Capacitor на GitHub Actions и сохраняет debug APK как artifact.

Для установки на телефон достаточно debug APK. Для публикации в Google Play понадобится отдельная release-сборка и безопасное хранение keystore в GitHub Secrets. Секреты репозитория не создаются автоматически этим workflow.

## Игровой цикл
- Пять районов с разными рисками и ценами.
- Четыре уровня автомобилей, случайное состояние и скрытые дефекты.
- Проверка истории, покупка, ремонт и продажа.
- Деньги, энергия, репутация, ежедневные расходы и случайные события.
- Автосохранение в localStorage и сброс прогресса кнопкой «Новая игра».

## Тесты
`npm test`
