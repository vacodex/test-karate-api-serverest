# 🥋 Karate DSL – API Automation Framework

Automatización de pruebas de servicios REST utilizando **[Karate DSL](https://github.com/karatelabs/karate)**.  

El objetivo de este proyecto es validar endpoints mediante *tests declarativos en Gherkin*, con esquemas reutilizables, ejecución paralela y generación de reportes automáticos.

---

## 📦 Requisitos previos

Tener instalados los siguientes componentes:

| Herramienta | Versión recomendada | Comando de verificación |
|--------------|--------------------|--------------------------|
| **Java** | 17 o superior | `java -version` |
| **Maven** | 3.8+ | `mvn -v` |

---

## 📁 Estructura del proyecto

```bash
src
├── test
│   └── java
│       ├── bdd
│       │   ├── users
│       │   │   ├── create_user.feature
│       │   │   ├── delete_user.feature
│       │   │   ├── find_id_user.feature
│       │   │   ├── find_users.feature
│       │   │   └── update_user.feature
│       │   └── ApiTest.java
│       ├── helpers
│       │   ├── hp_create_user_active.feature
│       │   └── hp_create_user.feature
│       ├── request
│       │   └── req_create_user.json
│       ├── schema
│       │   ├── sch_res_create_user.json
│       │   └── sch_res_find_user.json
│       ├── utils
│       │   └── random_email.js
│       ├── karate-config.js
│       └── logback-test.xml
├── pom.xml
└── README.md
```

---

## ▶️ Scripts para ejecuciones

### 🔹 Ejecutar todos los tests

```bash
mvn clean test
```

### 🔹 Ejecutar por tag

```bash
mvn clean test -Dkarate.options="--tags @users"
```

### 🔹 Ejecutar con un entorno definido

```bash
mvn clean test -Dkarate.env=cert
```

### 🔹 Ejecutar con entorno y tag definido

```bash
mvn clean test -Dkarate.env=cert -Dkarate.options="--tags @create_user_01"
```

---

## 📊 Reportes

Karate genera reportes automáticos en:

```bash
target/karate-reports/
```

Abrir en el navegador:

```bash
open target/karate-reports/karate-summary.html
```