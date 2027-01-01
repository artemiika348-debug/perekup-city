# Перекуп: Большой город — Godot 4

This is the Godot migration branch. The previous Unity prototype is preserved on `unity-open-world-prototype`; the original web prototype remains on `main`.

## Open the project
1. Install Godot 4.3 or a newer compatible Godot 4.x release.
2. Import this repository folder in the Godot Project Manager (select `project.godot`).
3. Open and run `scenes/main.tscn`.

## Current prototype
- Procedurally generated greybox city with roads, buildings and a school.
- Third-person character movement, camera follow, keyboard and basic touch controls.
- Persistent wallet (25,000 ₽ start), car dealership buy/sell loop, and a simple drivable car.
- School attendance interaction with a 500 ₽ allowance penalty for skipping.
- In-game smartphone with searchable car listings, vehicle inspection reports, seller chats, price offers/negotiation, an email inbox, and a fictional Bank app.
- Bank app: virtual debit account, cash deposits and withdrawals, player-to-NPC transfer simulation, and saved transaction history.
- Seller conversations persist in a separate local phone save file.
- Two-finger mobile movement/look input plus an on-screen action/exit button.
- Intro story from birth through kindergarten and school to ninth grade (age 15).

## Android
Install Android export templates from the matching Godot version, Android SDK, and Java 17. In Godot Editor, configure Editor Settings > Export > Android, then add an Android preset in Project > Export. Set package name to `com.perekupcity.game`, orientation to landscape, and export an APK.

## Honest status
This is an early playable source prototype, not a finished game. The city is made from primitive greybox geometry. The car and school systems are first-pass greybox mechanics and still need in-editor testing and refinement. NPCs, a wider vehicle catalogue, real car trading, polished mobile UI, sound, animations, production art, and a tested Android APK are not implemented yet.


## Телефон, заказы и разборка техники

- В приложении «Объявления» доступны тестовые объявления автомобилей и смартфонов: поиск, просмотр описания, игровая проверка, сообщения продавцу, торг и покупка.
- Вкладка «Заказы» содержит игровые заявки клиентов. Для сдачи заказа нужно владеть подходящим автомобилем или смартфоном; награда начисляется на наличные.
- Вкладка «Разборка» — домашняя мастерская. Купленные смартфоны можно разобрать; устройство удаляется из инвентаря, а выручка от деталей начисляется случайно в пределах заданного игрового диапазона.
- Почта показывает уведомления о доступных заказах, покупках и завершённой разборке. Переписки и почтовые уведомления сохраняются в `user://phone.cfg`.
- Заказы, цены, продавцы и проверки — внутриигровые данные, не реальные объявления или внешние сервисы. Сроки в карточках заказов пока информационные и не отсчитываются игровым таймером.


## Ремонт телефонов и автомобилей

- В городе добавлены физические точки взаимодействия: домашний рабочий стол для смартфонов и гараж/сарай для автомобиля. Подойди, наведи камеру и нажми E; на мобильном устройстве доступна кнопка действия.
- В телефоне появились игровые магазины OZON и Wildberries. Заказанные инструменты, расходники и детали сразу добавляются в склад мастерской, а почта получает уведомление о доставке. Это внутриигровые магазины, они не подключаются к реальным маркетплейсам.
- Ремонт телефона проходит на домашнем рабочем столе по этапам: внешний осмотр, вскрытие корпуса и отключение батареи, проверка шлейфов и платы, замена экрана/аккумулятора/разъёма, очистка контактов, проклейка и сборка, функциональная проверка камер, звука, сенсора, сети и зарядки. Некоторые этапы требуют купленных деталей.
- Ремонт машины проходит в гараже: диагностика, масло и фильтры, электрика, тормоза, подвеска, охлаждение и финальная проверка/тест-драйв. Для этапов нужны соответствующие запчасти.
- Инвентарь деталей, этапы ремонта и состояние автомобиля сохраняются в сохранении игры. Это пока последовательные игровые операции, без симуляции точной физики винтов, пайки или отдельных инструментов.
