# Анализ рентгеновских снимков COVID-19 на Apache Spark

![Spark](https://img.shields.io/badge/Spark-3.5.0-E25A1C?logo=apachespark&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.10-blue?logo=python&logoColor=white)
![PySpark](https://img.shields.io/badge/PySpark-3.5.1-E25A1C?logo=apachespark&logoColor=white)
![Pandas](https://img.shields.io/badge/Pandas-2.3-150458?logo=pandas&logoColor=white)

Проект по обработке и анализу метаданных рентгеновских снимков для выявления COVID-19 с использованием Apache Spark.

---

## О проекте

Данный проект демонстрирует применение технологий Big Data для анализа медицинских данных. Реализованы:
- ETL-пайплайн на PySpark
- SQL-аналитика через Spark SQL
- ML-модели для классификации (Logistic Regression, Random Forest)
- Визуализация результатов

---

## Технологии

- **Apache Spark** — распределённая обработка данных
- **PySpark** — Python API для Spark
- **Spark MLlib** — машинное обучение
- **Pandas, Matplotlib, Seaborn** — анализ и визуализация
- **Docker** — контейнеризация окружения

---

## Данные

Используется публичный датасет COVID-19 Chest X-Ray:
- Источник: https://github.com/ieee8023/covid-chestxray-dataset
- Файл метаданных: `metadata.csv`
- Поля: patientid, age, sex, finding, view, date и др.

> Изображения и исходный CSV не включены в репозиторий.

---

## Структура

```
├── data_preprocessing.ipynb      # ETL и очистка данных
├── ml_logistic_model.ipynb       # Логистическая регрессия
├── ml_forest_model.ipynb         # Random Forest
├── sql_queries.ipynb             # SQL-аналитика
├── spark_test.ipynb              # Тест Spark
├── docker-compose.yml            # Docker-окружение
├── Dockerfile                    # Образ контейнера
├── data/
│   └── covid_dataset/
│       ├── metadata.csv          # (не в Git)
│       ├── metadata_optimized/   # Parquet
│       └── metadata_cleaned.csv/ # CSV
├── report_images/                # Графики
│   ├── diag_pie.png
│   ├── age_groups_bar.png
│   ├── logistic_regression/
│   └── random_forest/
└── report_data/                  # Результаты SQL
    ├── q1_diagnosis_by_sex.csv
    ├── q2_top5_locations.csv
    └── ...
```

---

## Запуск

```bash
docker compose up -d
docker logs xray-jupyter 2>&1 | grep -m1 'http://.*token='
```

Откройте Jupyter по адресу http://localhost:8888 с токеном.

**Порядок выполнения:**
1. `data_preprocessing.ipynb` — подготовка данных
2. `sql_queries.ipynb` — SQL-анализ
3. `ml_logistic_model.ipynb` — логистическая регрессия
4. `ml_forest_model.ipynb` — случайный лес

---

## ETL-пайплайн

Обработка данных включает:
- Удаление дубликатов и служебных колонок
- Унификация диагнозов → `finding_unified`
- Парсинг дат разных форматов
- Обработка возраста → `age_numeric`, `age_group`
- Создание бинарного признака `is_covid`

Результат сохраняется в Parquet и CSV.

---

## SQL-аналитика

Реализовано 8 аналитических запросов:
- Распределение диагнозов по полу
- ТОП-5 локаций по COVID
- Динамика заболеваний по месяцам
- Self-join для анализа пар пациентов
- Скользящее среднее возраста
- И другие

---

## Машинное обучение

Две модели классификации `is_covid`:

| Модель | AUC ROC | AUC PR | Accuracy |
|--------|---------|--------|----------|
| Logistic Regression | ~0.90 | ~0.94 | ~0.83 |
| Random Forest | ~0.94 | ~0.96 | ~0.86 |

---

## Визуализация

![Возрастные группы](report_images/age_groups_bar.png)

![Распределение диагнозов](report_images/diag_pie.png)

![ROC Random Forest](report_images/random_forest/roc_curve.png)

---

## Версии

- Spark: 3.5.0
- Python: 3.10.12
- PySpark: 3.5.1
- Pandas: 2.3.0
- Java: 11
