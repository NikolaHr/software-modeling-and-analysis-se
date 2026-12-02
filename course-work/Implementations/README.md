# PCPartPicker – курсова работа по софтуерно моделиране и анализ

**Факултетен номер:** 2410321017
**Име на проекта:** PCPartPicker
**Платформа:** PCPartPicker – онлайн платформа за планиране и сравнение на компоненти за персонални компютри

## Кратко описание
Проектът моделира платформата PCPartPicker. Потребителите сглобяват виртуални конфигурации (билдове) от компоненти, проверяват съвместимостта им, следят цените в различни магазини във времето и пишат ревюта.

Проектът включва:
1. **Концептуален модел** (Chen's notation): 9 обекта, 9 връзки.
2. **Логически модел** (Crow's Foot notation): 10 таблици, 51 колони, връзка много към много между билдове и компоненти (таблица `BuildComponents`).
3. **Релационна база данни** (MS SQL Server) с примерни данни, една функция, една съхранена процедура и един тригер.
4. **Data Warehouse** (UML notation, звездна схема): 3 таблици факти и 6 таблици измерения, плюс ETL скрипт.
5. **Power BI отчет** върху Data Warehouse с визуализации за цени, билдове, ревюта и потребители.

## Структура на папката
```
2410321017/
├── README.md
├── diagrams/
│   ├── 01_conceptual_model_chen.drawio
│   ├── 02_logical_model_crowsfoot.drawio
│   └── 03_data_warehouse_uml.drawio
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_programmability.sql
│   ├── 03_seed_data.sql
│   ├── 04_create_dwh.sql
│   └── 05_etl.sql
└── powerbi/
    ├── PCPartPicker.pbix
    └── screenshots/
```

## Необходим софтуер

- Microsoft SQL Server Express и SQL Server Management Studio (SSMS)
- Power BI Desktop
- draw.io (diagrams.net) за отваряне на диаграмите

## Инсталация и стартиране
Всички скриптове се изпълняват в SSMS (бутон Execute или F5), по реда по-долу.

1. Свържи се със сървъра в SSMS (например `localhost\SQLEXPRESS`; ако се появи грешка за сертификат, сложи отметка на **Trust server certificate**).
2. Изпълни `sql/01_create_tables.sql`: създава базата `PCPartPicker` и таблиците (изпълнява се веднъж).
3. Изпълни `sql/02_programmability.sql`: създава функцията `fn_BuildTotalPrice`, процедурата `sp_PublishBuild` и тригера `trg_Components_PreventDelete`.
4. Изпълни `sql/03_seed_data.sql`: пълни базата с примерни данни (може да се пуска многократно).
5. Изпълни `sql/04_create_dwh.sql`: създава базата `PCPartPicker_DW` (Data Warehouse).
6. Изпълни `sql/05_etl.sql`: пълни Data Warehouse от основната база (може да се пуска многократно).
7. Отвори `powerbi/PCPartPicker.pbix` в Power BI Desktop. При нужда промени източника на данни (**Transform data → Data source settings**) към твоя сървър и базата `PCPartPicker_DW`, после натисни **Refresh**.
8. Диаграмите от папка `diagrams/` се отварят в draw.io (File → Open from → Device).

## Тестване на базата
```sql
USE PCPartPicker;
SELECT BuildId, Name, dbo.fn_BuildTotalPrice(BuildId) AS TotalPriceEUR FROM Builds;  -- функция
EXEC dbo.sp_PublishBuild @BuildId = 6;   -- успешно публикуване
EXEC dbo.sp_PublishBuild @BuildId = 3;   -- грешка: платката не се побира в кутията
EXEC dbo.sp_PublishBuild @BuildId = 5;   -- грешка: слабо захранване
DELETE FROM Components WHERE ComponentId = 3;  -- тригерът блокира изтриването
```

## Основни обекти в базата
| Обект | Описание |
|---|---|
| Функция `fn_BuildTotalPrice` | Обща цена на билд от най-ниските текущи налични цени в EUR |
| Процедура `sp_PublishBuild` | Проверява съвместимост (сокет, тип RAM, форм фактор, дължина на видеокартата, захранване с резерв 20%) и публикува билда |
| Тригер `trg_Components_PreventDelete` | Забранява изтриване на компонент, който участва в билдове |

## Power BI отчет
Отчетът е изграден върху `PCPartPicker_DW` и съдържа: средна цена по месеци и категории, топ 10 компоненти в билдове, средна оценка по категория, средна цена на билд по държава, матрица със средни цени по категория и магазин, карти с общите показатели и филтри.
