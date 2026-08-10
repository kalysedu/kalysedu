# kalysedu

Учебный репозиторий для курса верстальщиков. Каждый ученик работает в своей папке
в корне репозитория (например `aibek/`) и при пуше в `main` его работа автоматически
появляется на сервере по адресу `http://domain.com/aibek/`.

Структура:

```
kalysedu/
├── example/          ← пример проекта (структура папки ученика)
│   ├── index.html
│   ├── css/style.css
│   ├── js/script.js
│   └── images/placeholder.svg
├── aibek/            ← так будет выглядеть папка каждого ученика
│   └── index.html
├── .github/workflows/deploy.yml   ← автодеплой на сервер по push в main
├── scripts/deploy.sh              ← ручной деплой (без GitHub Actions)
└── nginx/kalysedu.conf.example    ← пример конфига nginx для сервера
```

Для учеников — см. [CONTRIBUTING.md](./CONTRIBUTING.md).

## Настройка автодеплоя (один раз)

Деплой идёт через GitHub Actions: при каждом push в `main` весь репозиторий
(кроме служебных файлов) заливается на сервер по `rsync` через SSH.

### 1. Сервер

- Нужен VPS с SSH-доступом и nginx.
- Создай отдельного пользователя для деплоя (или используй существующего) и
  папку под сайт, например `/var/www/kalysedu`.
- Сгенерируй SSH-ключ **без пароля** специально для деплоя и добавь публичную
  часть в `~/.ssh/authorized_keys` пользователя деплоя на сервере:

  ```
  ssh-keygen -t ed25519 -f deploy_key -C "kalysedu-deploy" -N ""
  ssh-copy-id -i deploy_key.pub deploy@SERVER_HOST
  ```

- Настрой nginx по примеру [`nginx/kalysedu.conf.example`](./nginx/kalysedu.conf.example):
  `root` должен указывать на ту же папку, что и `DEPLOY_PATH` ниже.

### 2. Секреты в GitHub

В репозитории: **Settings → Secrets and variables → Actions → New repository secret**.
Добавь:

| Secret             | Значение                                              |
|--------------------|--------------------------------------------------------|
| `SSH_PRIVATE_KEY`  | содержимое приватного ключа `deploy_key` целиком       |
| `SERVER_HOST`      | IP или домен сервера                                   |
| `SERVER_USER`      | пользователь для SSH (например `deploy`)                |
| `SERVER_PORT`      | порт SSH, если не 22 (необязательно)                    |
| `DEPLOY_PATH`      | путь на сервере, например `/var/www/kalysedu`           |

После этого любой push в `main` (в том числе от учеников) будет сам заливаться
на сервер — см. workflow [`.github/workflows/deploy.yml`](./.github/workflows/deploy.yml).

### 3. Проверка

Запусти деплой вручную: вкладка **Actions → Deploy to server → Run workflow**,
либо просто сделай push в `main`. После этого `http://domain.com/example/`
должен показать страницу из папки `example/`.

Если нужно продеплоить руками с локальной машины (например, чтобы проверить
доступы до того как настраивать GitHub Actions):

```
SERVER_HOST=... SERVER_USER=... DEPLOY_PATH=... ./scripts/deploy.sh
```

## Как это работает

- `rsync -az --delete` копирует всё содержимое репозитория (кроме `.git`,
  `.github`, `scripts`, `nginx`, `README.md`, `CONTRIBUTING.md`) в `DEPLOY_PATH`
  на сервере, сохраняя структуру папок один в один.
- nginx отдаёт `DEPLOY_PATH` как `root`, поэтому папка `aibek/` с `index.html`
  внутри автоматически становится доступна на `domain.com/aibek/` — никакой
  дополнительной настройки под каждого ученика не нужно.
- `--delete` означает, что если ученик удалит файл и запушит это — файл
  удалится и на сервере. Работы никого другого это не касается, `rsync`
  просто зеркалирует репозиторий целиком.
