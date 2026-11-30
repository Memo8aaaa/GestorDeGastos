# Reglas del proyecto
- Antes de hacer cualquier cambio, explica qué vas a hacer y espera mi aprobación.
- La app es un gestor de gastos personales. Cada usuario solo ve y edita sus propios gastos.
- Trabaja en pasos pequeños: una pantalla o funcionalidad a la vez. Nunca todo en un solo paso.
- Proyecto Flutter. Usa firebase_auth (usuario/contraseña) y cloud_firestore
  con datos en tiempo real (streams / snapshots).
- Pantallas mínimas: Login, Registro y Funcionalidad principal.
- NO usar Docker. NO hacer MVPs ni código de relleno: todo debe funcionar.
- Sigue OWASP: valida entradas, no pongas claves ni secretos en el código,
  configura reglas de seguridad de Firestore (cada usuario solo accede a sus datos),
  maneja errores sin mostrar información sensible.
- Si algo no está claro, pregúntame en lugar de suponer.
- Responde siempre en español, incluyendo las explicaciones antes de pedir permiso.