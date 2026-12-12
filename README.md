# Nano Detailing — sitio web

Web de Nano Detailing, estética vehicular y car detailing en Córdoba (Justo José de Urquiza 2869).

| Archivo | Para qué |
|---|---|
| `index.html` | La web pública (HTML + CSS + JS, sin frameworks, mobile-first). |
| `admin.html` | Panel de Lucas: cargar autos, cambiar la etapa, avisar por WhatsApp. |
| `supabase.sql` | Crea la base de datos del seguimiento "Mi auto". |
| `img/`, `video/` | Fotos y videos. Se cargan en la lista `GALERIA` del JS de `index.html` (ej: `src:"img/pulido1.jpg"`). |

- **Turnos:** el formulario arma un mensaje y abre WhatsApp al +54 9 351 517-2725.
- **Mi auto:** el cliente pone patente + código de 6 números y ve la etapa. Mientras Supabase no esté configurado, funciona en modo prueba (AB123CD / 123456).

## Configurar Supabase (una sola vez, ~10 minutos)

1. Crear una cuenta y un proyecto gratis en https://supabase.com (región: São Paulo).
2. **SQL Editor → New query:** pegar todo `supabase.sql`, cambiar `EMAIL_DE_LUCAS@ejemplo.com` por el email de Lucas y apretar **Run**.
3. **Authentication → Users → Add user → Create new user:** el mismo email de Lucas y una contraseña. Marcar "Auto Confirm User".
4. **Authentication → Sign In / Providers:** desactivar "Allow new users to sign up" (así nadie más se puede registrar).
5. **Project Settings → API Keys:** copiar la *Project URL* y la *Publishable key* (o *anon key*) y pegarlas en `SUPABASE_URL` y `SUPABASE_KEY`, al principio del JavaScript de **`index.html` y `admin.html`**.
   ⚠️ Nunca pegues la *secret key* / *service_role* en la web.
6. En `admin.html`, poner en `URL_WEB` la dirección de la web publicada (se usa en el mensaje con el código).

Para sumar otro administrador: agregá su email en la tabla `admins` (Table Editor) y crealo en Authentication → Users.

> En el plan gratis, Supabase pausa el proyecto si pasa 1 semana sin uso. Si Lucas usa el panel todos los días no pasa; si se pausa, se reactiva desde el panel de Supabase.

## Uso diario (Lucas)

1. Entrar a `tuweb.com/admin.html` con su email y contraseña.
2. Cuando entra un auto: **Nuevo auto** → se genera el código → **Mandar por WhatsApp** al cliente.
3. A medida que avanza: tocar la etapa (Recibido → … → Listo para retirar), escribir una nota si quiere y **Avisar estado**.
4. Cuando lo retiran: **Entregado**.

## Publicar
Sitio estático: GitHub Pages (Settings → Pages → rama `main`, carpeta raíz) o Netlify arrastrando la carpeta.
