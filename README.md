# 🚀 Laravel + Docker Setup (Beginner to Working System)

![Docker](https://img.shields.io/badge/Docker-Containerized-blue)
![Laravel](https://img.shields.io/badge/Laravel-PHP_Framework-red)
![Nginx](https://img.shields.io/badge/Nginx-Web_Server-green)
![MySQL](https://img.shields.io/badge/MySQL-Database-orange)

---

# 📌 Overview

This project demonstrates how I set up a **Laravel application using Docker**, including:

* Nginx (web server)
* PHP-FPM (runtime)
* MySQL (database)
* Composer (dependency manager)

It also documents **real issues faced** and how they were resolved (permissions, volumes, environment config).

---

# 🧠 What I Learned

* Docker containers and isolation
* Bind mounts and how they override container files
* File permissions (Linux vs Windows)
* Laravel environment configuration
* Nginx + PHP-FPM architecture

---

# 📁 Project Structure

```
project/
├── Dockerfiles/
│   ├── php.dockerfile
│   ├── composer.dockerfile
├── nginx/
│   └── nginx.conf
├── src/                # Laravel application
├── docker-compose.yml
├── .env
```

---

# ⚙️ Setup Instructions

## 1️⃣ Create Laravel Project

```bash
docker compose run composer create-project laravel/laravel .
```

✔ Creates Laravel project inside `src/`

---

## 2️⃣ Start Containers

```bash
docker compose up -d --build
```

---

## 3️⃣ Open in Browser

```
http://localhost:8000
```

---

# 🐳 Docker Configuration

## PHP Container

* Uses `php:8.4-fpm-alpine`
* Installs required extensions:

```dockerfile
RUN docker-php-ext-install pdo pdo_mysql
```

---

## Nginx Container

* Serves static files
* Routes requests to PHP-FPM

---

## MySQL Container

* Stores application data

---

## Composer Container

* Used to install Laravel and dependencies

---

# ⚠️ Issues Faced & Fixes

---

## ❌ 1. Permission Denied Errors

### Problem

Laravel couldn’t write to:

* `storage/`
* `bootstrap/cache/`

---

### ✅ Fix

```bash
docker compose exec -u root php chmod -R 777 storage bootstrap/cache /tmp
```

---

### 🧠 Why

* Files owned by host user
* PHP runs as `www-data`
* No write access → Laravel crashes

---

## ❌ 2. Dockerfile `chown` Not Working

```dockerfile
RUN chown -R www-data:www-data .
```

---

### 🧠 Why It Failed

Bind mounts override container filesystem:

```yaml
- ./src:/var/www/html
```

👉 So Dockerfile changes are ignored at runtime

---

## ❌ 3. Database Session Error

```
SQLSTATE[42S02]: Table 'sessions' doesn't exist
```

---

### Cause

```env
SESSION_DRIVER=database
```

But no table existed

---

### ✅ Temporary Fix

```env
SESSION_DRIVER=file
CACHE_STORE=file
QUEUE_CONNECTION=sync
```

---

# 🔄 Switching to Database (Proper Setup)

## Step 1: Create Tables

```bash
docker compose exec php php artisan session:table
docker compose exec php php artisan cache:table
docker compose exec php php artisan queue:table
```

---

## Step 2: Run Migration

```bash
docker compose exec php php artisan migrate
```

---

## Step 3: Update `.env`

```env
SESSION_DRIVER=database
CACHE_STORE=database
QUEUE_CONNECTION=sync
```

---

## Step 4: Restart

```bash
docker compose down
docker compose up -d
```

---

# 🧠 Key Concepts

---

## 🔹 Containers Are Isolated

Each container has its own:

* Filesystem
* Processes

---

## 🔹 Bind Mounts

```
Host ↔ Container
```

* Share files
* Override container content

---

## 🔹 Permissions

```
User → runs process
Permissions → control access
```

---

## 🔹 Nginx vs PHP

| Component | Role                |
| --------- | ------------------- |
| Nginx     | Serves static files |
| PHP-FPM   | Executes Laravel    |

---

## 🔹 Windows vs Linux

* Windows uses ACL (icacls)
* Docker uses Linux permissions (rwx)
* Mapping causes permission issues

---

# ✅ Final Working State

* Laravel running on `http://localhost:8000`
* Docker containers working together
* Permissions fixed
* Sessions working (file or database)

---

# 🚀 Future Improvements

* Replace file cache with Redis
* Add queue worker container
* Remove `chmod 777` (use proper user mapping)
* Production-ready Docker setup (no bind mounts)

---

# 🧠 Final Takeaway

> Most issues were NOT code-related.

They were caused by:

* File permissions
* Docker volumes
* Environment configuration

---

# ⭐ If this helped you

Consider using this as a reference while learning:

* Docker
* Laravel
* Backend system design

---
