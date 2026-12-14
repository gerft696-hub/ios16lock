# IOS16Lock

Твик для iOS 12 (iPhone 5s и другие), который делает локскрин похожим на iOS 16:

- **часы** — полужирные (semibold), чуть крупнее стоковых;
- **дата** — semibold;
- **виджет-ряд под часами** — две «пилюли»: дата и заряд батареи (с индикатором и зелёной заливкой при зарядке).

Это UI-твик, а не порт системы: он перехватывает `SBFLockScreenDateView` из `SpringBoardFoundation.framework` и меняет внешний вид. Ничего не патчит в ядре и не требует перепрошивки.

---

## Требования

- iPhone 5s (или любое устройство) на **iOS 12.0 – 12.5.7**;
- джейлбрейк с работающей инъекцией твиков (unc0ver + Substitute / checkra1n + Substrate);
- для сборки — Theos (Linux/macOS) **или** GitHub Actions (см. ниже, самый простой путь на Windows).

---

## Сборка на Windows через GitHub Actions

Локально Theos под Windows не собирается, поэтому проще всего собрать `.deb` в облаке.

1. Создайте пустой репозиторий на GitHub (можно приватный).
2. Загрузите туда **содержимое папки `ios16lock`** (не саму папку, а файлы: `Makefile`, `Tweak.xm`, `control`, `IOS16Lock.plist`, `*.h`, `*.m`, папку `.github`).
   - Без git: на странице репозитория → **Add file → Upload files** → перетащите файлы.
3. Откройте вкладку **Actions** → workflow **Build tweak** → **Run workflow**.
4. Дождитесь зелёной галочки, откройте запуск → внизу **Artifacts** → скачайте `ios16lock-deb`.
5. В архиве будет `com.example.ios16lock_0.1.0_iphoneos-arm.deb`.

## Сборка локально (WSL / Linux / macOS)

```bash
# один раз
git clone --recursive https://github.com/theos/theos.git ~/theos
export THEOS=~/theos

# сборка
cd ios16lock
make package FINALPACKAGE=1
```

Результат — в `packages/`.

## Установка на устройство

Любой из способов:

- **Filza**: скопировать `.deb` на телефон, тапнуть по нему → Install.
- **SSH**:
  ```bash
  scp packages/*.deb root@<ip-телефона>:/var/root/
  ssh root@<ip-телефона> "dpkg -i /var/root/*.deb && killall -9 SpringBoard"
  ```
- Через Cydia/Sileo, если положить `.deb` в локальный репозиторий.

После установки SpringBoard перезапустится сам (в `Makefile` есть `after-install`), либо сделайте `killall -9 SpringBoard` вручную.

---

## Как это устроено

| Файл | Назначение |
|------|-----------|
| `Tweak.xm` | Хуки `SBFLockScreenDateView` и `SBFLockScreenDateSubtitleView` |
| `IOS16LockWidgetRow.{h,m}` | Контейнер виджет-ряда, обновление даты и батареи |
| `IOS16LockPill.{h,m}` | Полупрозрачная «пилюля» с текстом и опциональной иконкой |
| `IOS16LockBatteryView.{h,m}` | Рисуемая батарейка (Core Graphics) |

Ключевые хуки:

- `+[SBFLockScreenDateView timeFont]` — возвращает semibold-шрифт того же размера. Это безопаснее, чем двигать лейблы руками: вся внутренняя математика SpringBoardFoundation остаётся рабочей.
- `+[SBFLockScreenDateSubtitleView labelFont]` — semibold только для класса `SBFLockScreenDateSubtitleDateView`, чтобы не задеть подписи зарядки.
- `-[SBFLockScreenDateView layoutSubviews]` — один раз добавляет виджет-ряд и позиционирует его под часами.

## Настройка

Константы в начале `Tweak.xm`:

```objc
static const CGFloat kClockScale       = 1.06;  // 1.0 = стоковый размер часов
static const CGFloat kWidgetRowGap     = 6.0;   // отступ от часов до виджетов
static const CGFloat kWidgetRowSidePadding = 24.0;
```

После правки — пересобрать и переустановить.

## Если что-то пошло не так

- **Ничего не изменилось** — проверьте, что твик реально загружен: в Cydia/Sileo пакет установлен, а в `Settings` нет конфликтующего твика на локскрин (например, другого clock-твика). Также убедитесь, что инъекция включена (Substrate/Substitute).
- **Часы обрезаются** — поставьте `kClockScale = 1.0`: на 4-дюймовом экране запас по ширине небольшой.
- **Виджет-ряд перекрывает уведомления** — увеличьте `kWidgetRowGap` не поможет; уменьшите его до `2.0` или уберите дату из ряда (оставьте только батарею).
- **Устройство в бутлупе** — зажмите кнопки громкости при загрузке (unc0ver: safe mode), удалите пакет через SSH: `dpkg -r com.example.ios16lock`.

## Ограничения

Это не «порт iOS 16». Настоящий порт невозможен: iOS закрыта, подпись Apple не даёт загрузить чужую версию, а в iOS 16 нет драйверов для A7. Здесь только визуальная стилизация теми элементами, которые реально существуют на iOS 12.
