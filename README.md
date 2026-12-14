# Taquería Lety · App de pedidos a domicilio

Aplicación móvil hecha con **Flutter** y **Firebase** para que los clientes de
una taquería vean el menú, armen su plato, paguen en línea y sigan su pedido
hasta que llega a casa.

## Funciones

- **Acceso** con correo y contraseña, con Google o como invitado.
- **Menú** por categorías, paquetes y armado de platos a la medida.
- **Carrito y pago con tarjeta** mediante Stripe.
- **Zona de reparto**: la dirección se geocodifica y se valida contra un radio
  configurable.
- **Seguimiento del pedido** con notificaciones push en cada cambio de estado.
- **Cancelación con reembolso** mientras el pedido no esté en preparación.
- **Reclamaciones** con fotos de evidencia sobre pedidos entregados.
- **Asistente de chat** basado en reglas, con salida a WhatsApp.
- **Perfil** con datos de entrega y gráfica de consumo.

## Tecnologías

| Área | Herramientas |
|---|---|
| App | Flutter, Dart, Provider |
| Autenticación y datos | Firebase Auth, Cloud Firestore, Firebase Storage |
| Servidor | Cloud Functions (TypeScript, Node 22) |
| Pagos | Stripe (Payment Sheet y webhooks) |
| Notificaciones | Firebase Cloud Messaging, notificaciones locales |
| Ubicación | Geolocator, Geocoding, Google Geocoding API |
| Protección | Firebase App Check, reglas de Firestore |

## Decisiones de diseño

- **El servidor calcula el cobro.** La app solo envía ids y cantidades; los
  precios se leen de Firestore en `createCheckout`, que además vuelve a validar
  la zona de reparto.
- **El pago lo confirma Stripe, no el teléfono.** El pedido nace como
  `pendiente_pago` y cambia a `pendiente` cuando llega el webhook firmado.
- **Limpieza automática** de pedidos que nunca se pagaron.
- **Reglas de seguridad** en [`firestore.rules`](firestore.rules) para que cada
  cliente solo acceda a sus propios datos.

## Estructura

```
lib/
├── config/      Textos y constantes
├── models/      Modelos de datos
├── providers/   Estado de la app (Provider)
├── screens/     Pantallas, agrupadas por función
├── services/    Firebase, pagos, ubicación y notificaciones
├── theme/       Colores, espaciado y tema
├── widgets/     Componentes reutilizables
└── main.dart
functions/       Cloud Functions (pagos, cancelaciones y avisos)
test/            Pruebas unitarias y de widgets
docs/            Modelo de reclamaciones y aviso de privacidad
```

## Cómo ejecutarlo

Necesitas Flutter (Dart 3.11.4 o superior), Node 22, Firebase CLI, un proyecto
de Firebase y una cuenta de Stripe en modo de prueba.

1. Instala las dependencias:

   ```bash
   flutter pub get
   npm --prefix functions install
   ```

2. Copia `.env.example` a `.env` y completa las claves **públicas**.
3. Conecta tu propio proyecto de Firebase con `flutterfire configure`.
4. Guarda los secretos del servidor:

   ```bash
   firebase functions:secrets:set STRIPE_SECRET_KEY
   firebase functions:secrets:set STRIPE_WEBHOOK_SECRET
   firebase functions:secrets:set GEOCODING_API_KEY
   ```

5. Publica reglas y funciones con `firebase deploy`, y registra la URL de
   `stripeWebhook` en Stripe (evento `payment_intent.succeeded`).
6. Crea en Firestore la colección `products` y el documento `config/delivery`
   (`lat`, `lng`, `radius_km`).
7. Ejecuta la app con `flutter run`.

## Pruebas

```bash
flutter analyze
flutter test
```
