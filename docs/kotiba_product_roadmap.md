# Kotiba Product Roadmap

## 1. Hozirgi holat

Loyiha hozir Flutter Android ilova sifatida ishlayapti. U quyidagi qismlarni o'z ichiga oladi:

- ovoz yozib olish
- Uzbek STT orqali matnga aylantirish
- AI orqali eslatma title va vaqt bo'yicha taklif olish
- lokal Drift bazaga reminder saqlash
- Android alarm va notification orqali eslatish

Bu boshlang'ich demo uchun yomon emas, lekin haqiqiy Kotiba mahsulotiga aylanishi uchun arxitektura yetarli emas.

## 2. Asosiy muammolar

### 2.1. AI va voice qatlam juda sayoz

- AI faqat `title`, `category`, `suggestedHour`, `suggestedMinute` qaytaradi
- `task`, `note`, `expense`, `follow-up`, `repeat`, `remind before` kabi tushunchalar yo'q
- STT -> AI -> reminder oqimi bitta joyda qattiq bog'langan

### 2.2. Reminder modeli juda tor

Hozirgi `Reminders` jadvali faqat:

- title
- category
- scheduledAt
- repeat
- alarmId
- completed

ni saqlaydi.

Kotiba mahsuloti uchun keyinchalik kerak bo'ladigan ustunlar yo'q:

- originalText
- normalizedText
- note
- sourceType
- remindBeforeMinutes
- reminderMessage
- status
- timezone
- deliveryState

### 2.3. Maxfiylik va security muammosi

API keylar hozir telefonda `SharedPreferences` ichida turibdi. Bu production uchun noto'g'ri.

To'g'ri yo'nalish:

- mobil ilova faqat backend bilan gaplashadi
- OpenAI, STT, TTS kalitlari backendda saqlanadi
- ilova xom audio yoki textni backendga yuboradi

### 2.4. UI va business logic aralashib ketgan

- ekranlar reminderni bevosita yaratadi
- voice provider bir vaqtning o'zida recording, internet check, STT va AI parse qiladi
- scheduling logikasi alohida service qatlamiga chiqmagan

## 3. Target arxitektura

Kotiba mahsulotini quyidagi qatlamlarga ajratish kerak:

### 3.1. Presentation layer

- Flutter UI
- Provider / Riverpod state
- faqat user interaction va rendering

### 3.2. Application layer

- voice flow orchestrator
- reminder lifecycle service
- command understanding service
- notification orchestration

### 3.3. Domain layer

- ReminderDraft
- KotibaIntent
- ParsedCommand
- ReminderPolicy
- VoiceProcessingResult

### 3.4. Data layer

- Drift database
- repository / dao
- local cache
- key-value preferences

### 3.5. Infrastructure layer

- STT provider
- TTS provider
- LLM provider
- alarm manager
- local notifications
- connectivity

## 4. Tavsiya etiladigan roadmap

### Phase 1. Local product skeletonni sog'lomlashtirish

- generated/build fayllarni gitdan chiqarish
- model va service qatlamini ajratish
- reminder/task/voice oqimini modul qilish
- reminder parserni AI + rule-based hybrid qilish

### Phase 2. Kotiba domainini kengaytirish

- `ReminderDraft`
- `TaskDraft`
- `NoteDraft`
- `ExpenseDraft`
- `ParsedKotibaCommand`

- AI endi faqat oddiy title emas, strukturalangan niyat qaytarsin

### Phase 3. Reminder engine

- remind before logic
- snooze logic
- repeat policy
- overdue grace period
- reminder state machine
- restore on reboot

### Phase 4. Backend-first arxitektura

- mobile app -> backend
- backend -> OpenAI / STT / TTS
- keylar backendga ko'chadi
- AI promptlar markazlashtiriladi

### Phase 5. Kotiba mahsulotiga kengayish

- notes
- expenses
- calendar
- daily briefing
- weekly report
- settings sync

## 5. Shu sprint uchun tavsiya

Hozir eng to'g'ri uch qadam:

1. generated/build tozalashni yakunlash
2. reminder/task/voice oqimini service qatlamiga ajratish
3. AIga to'liq tayanmaydigan hybrid parser qurish

Bu yo'nalish bilan UI'ni buzmasdan, mahsulotning ichki sifatini sezilarli ko'tarish mumkin.
