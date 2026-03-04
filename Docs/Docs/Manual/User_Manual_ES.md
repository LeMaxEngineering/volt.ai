# Manual de Usuario VOLT.AI
## Asistente de Cálculos Eléctricos para NEC 2023

---

## Tabla de Contenidos

1. [Introducción](#introducción)
2. [Primeros Pasos](#primeros-pasos)
3. [Navegación de la App](#navegación-de-la-app)
4. [Funciones](#funciones)
   - [Calculadora de Circuitos de Motor](#calculadora-de-circuitos-de-motor)
   - [Cálculos de Alimentadores](#cálculos-de-alimentadores)
   - [Análisis de Caída de Tensión](#análisis-de-caída-de-tensión)
5. [Configuración](#configuración)
6. [Entendiendo los Resultados](#entendiendo-los-resultados)
7. [Seguridad y Cumplimiento](#seguridad-y-cumplimiento)
8. [Solución de Problemas](#solución-de-problemas)
9. [Especificaciones Técnicas](#especificaciones-técnicas)

---

## Introducción

VOLT.AI es una aplicación profesional de cálculos eléctricos diseñada para electricistas, ingenieros eléctricos y contratistas. La aplicación proporciona cálculos conformes al NEC 2023 para circuitos de motores, alimentadores y análisis de caída de tensión, con documentación procedimental generada por IA.

### Características Principales

- **Conforme al NEC 2023**: Todos los cálculos siguen el Código Eléctrico Nacional edición 2023
- **Soporte Multi-idioma**: Disponible en Inglés, Español y Francés
- **Procedimientos Generados por IA**: Guías paso a paso basadas en artículos del NEC
- **Integración de Cámara**: Escanee placas de motores para extracción automática de datos
- **Reportes Técnicos**: Genere documentos PDF detallados con cálculos
- **Capacidad Offline**: Los cálculos principales funcionan sin conexión a internet

---

## Primeros Pasos

### Requisitos del Sistema

- **iOS**: iOS 14.0 o posterior
- **Android**: Android 8.0 (API 26) o posterior
- **Almacenamiento**: 150 MB de espacio disponible

### Instalación

1. Descargue VOLT.AI desde App Store (iOS) o Google Play Store (Android)
2. Abra la aplicación
3. Revise y acepte el descargo de responsabilidad legal
4. Configure sus ajustes predeterminados (edición NEC, material del conductor)

### Primer Inicio

En el primer inicio, verá:
1. **Pantalla de Inicio**: Marca de la aplicación e inicialización
2. **Pantalla de Bienvenida**: Descargo de responsabilidad y términos de uso
3. **Pantalla de Configuración**: Establezca sus preferencias

---

## Navegación de la App

### Pantallas Principales

| Pantalla | Descripción |
|----------|-------------|
| **Inicio** | Pantalla de carga con logo de la app |
| **Bienvenida** | Aceptación del descargo de responsabilidad |
| **Configuración** | Preferencias de edición NEC y material |
| **Selección de Tareas** | Panel para elegir tipos de cálculo |
| **Entrada de Motor** | Ingrese parámetros del motor o escanee la placa |
| **Resultados** | Vea resultados del cálculo y reporte técnico |

### Flujo de Navegación

```
Inicio → Bienvenida → Configuración → Selección de Tareas
                                        ↓
                             ┌──────────┼──────────┐
                             ↓          ↓          ↓
                         Motores   Alimentadores  Caída Tensión
                             ↓
                    Entrada de Motor
                             ↓
                         Resultados
```

---

## Gestión de Cuenta e Inicio de Sesión

### Opciones de Inicio de Sesión

- **Continuar como Invitado**: Explore las calculadoras sin sincronización en la nube.
- **Correo y Contraseña**: Acceda a guardado de proyectos y administración de credenciales.
- **Google Sign-In**: Disponible en Android, iOS y Web mediante el flujo emergente de Firebase.

> **Tip**: Después de aceptar el descargo en la Pantalla de Bienvenida, toque **Continuar con Google** o **Continuar con correo** para autenticarse. En la web ya no es necesario editar `index.html`; Firebase gestiona el flujo OAuth.

### Cambio de Contraseña (Usuarios de Correo)

1. Inicie sesión con su cuenta de correo y contraseña.
2. Toque el **ícono de engranaje** en cualquier pantalla para abrir el Modal de Ajustes.
3. En **Acciones de Cuenta**, elija **Cambiar contraseña**.
4. Ingrese su contraseña actual y luego la nueva dos veces (mínimo 8 caracteres).
5. Presione **Actualizar**. Verá una confirmación cuando el cambio sea exitoso.

Si la contraseña actual es incorrecta o la confirmación no coincide, el cuadro mostrará mensajes en línea para corregirlos. Las cuentas que solo usan Google no muestran esta opción.

### Cerrar Sesión

Desde el Modal de Ajustes, toque **Cerrar sesión de forma segura**. La app regresa al flujo de Inicio/Bienvenida para que pueda autenticarse nuevamente o cambiar de cuenta.

---

## Funciones

### Calculadora de Circuitos de Motor

Calcule los requisitos completos del circuito derivado del motor basados en el Artículo 430 del NEC.

#### Parámetros de Entrada

| Parámetro | Opciones | Descripción |
|-----------|----------|-------------|
| **Caballos de Fuerza** | 0.5 - 200 HP | Potencia nominal del motor en HP |
| **Voltaje** | 208V, 230V, 460V, 575V | Voltaje del sistema |
| **Fase** | 1-Fase, 3-Fases | Tipo de sistema de potencia |
| **Tipo de Aislante** | THHN, THWN, XHHW | Aislante del conductor |
| **Tipo de Conduit** | EMT, PVC, IMC | Tipo de canalización |

#### Resultados del Cálculo

1. **Corriente a Plena Carga (FLC)**: De la Tabla 430.250 del NEC
2. **Tamaño del Conductor**: Dimensionado al 125% del FLC (Art. 430.22)
3. **Tamaño del Disyuntor**: Dimensionado al 250% del FLC (Art. 430.52)
4. **Cable de Tierra**: De la Tabla 250.122 del NEC
5. **Tamaño del Conduit**: Basado en el llenado del conductor

#### Uso del Escaneo de Cámara

1. Toque el ícono de cámara en la pantalla de Entrada de Motor
2. Posicione la placa del motor dentro del marco
3. Asegure buena iluminación y texto claro
4. La app extraerá: HP, Voltaje, Fase, FLC, RPM
5. Revise los datos extraídos y confirme

### Cálculos de Alimentadores

*(Disponible en actualización futura)*

### Análisis de Caída de Tensión

*(Disponible en actualización futura)*

---

## Configuración

Acceda a la configuración mediante el ícono de engranaje o durante la configuración inicial.

### Ajustes Disponibles

| Ajuste | Opciones | Predeterminado |
|--------|----------|----------------|
| **Edición NEC** | NEC 2020, NEC 2023, NEC 2026 | NEC 2023 |
| **Material del Conductor** | Cobre, Aluminio | Cobre |
| **Clasificación de Temperatura** | 60°C, 75°C, 90°C | 75°C |
| **Idioma** | English, Español, Français | Sistema |

---

## Entendiendo los Resultados

### Diseño de la Pantalla de Resultados

1. **Estado de Cumplimiento**: Marca verde para resultados conformes al NEC
2. **Especificaciones Rápidas**: Tamaño de cable, disyuntor, conduit, cable de tierra
3. **Procedimiento de IA**: Guía de instalación paso a paso
4. **Detalles del Cálculo**: Desglose de todos los cálculos

### Ejemplo de Salida

```
Motor: 10 HP, 460V, 3-Fases

Especificaciones del Circuito:
• FLC: 14.0 A (Tabla 430.250)
• Conductor: 14 AWG THHN Cu
• Disyuntor: 35 A (250% del FLC)
• Conduit: 1/2" EMT
• Tierra: 10 AWG Cu

Base del Cálculo:
• Conductor: 14.0 × 1.25 = 17.5 A → 14 AWG (20A @ 75°C)
• Disyuntor: 14.0 × 2.5 = 35 A → tamaño estándar 35 A
```

### Opciones de Exportación

- **Compartir**: Envíe resultados por correo/mensaje
- **Reporte PDF**: Genere documento técnico detallado
- **Guardar**: Almacene el cálculo para referencia posterior

---

## Seguridad y Cumplimiento

### Descargos de Responsabilidad Importantes

⚠️ **ADVERTENCIA**: Esta aplicación es solo una ayuda de cálculo. Siempre verifique todos los cálculos y consulte con un ingeniero eléctrico licenciado o inspector antes de la instalación.

- Todos los cálculos siguen los estándares del NEC 2023
- Las enmiendas locales pueden variar del NEC
- Siempre consulte con su Autoridad Competente (AHJ)
- Las condiciones de campo pueden requerir ajustes

### Cumplimiento del Código

VOLT.AI hace referencia a las siguientes tablas y artículos del NEC:

- **Tabla 430.250**: Corrientes a plena carga para motores
- **Tabla 310.16**: Ampacidades de conductores
- **Tabla 250.122**: Dimensionamiento del conductor de puesta a tierra
- **Artículo 430**: Motores y controladores de motores
- **Artículo 310**: Conductores para cableado general

---

## Solución de Problemas

### Problemas Comunes

| Problema | Solución |
|----------|----------|
| Cámara no enfoca | Limpie el lente, asegure iluminación adecuada |
| Escaneo de placa falla | Intente entrada manual, asegure texto claro |
| Cálculo parece incorrecto | Verifique que los parámetros coincidan con la placa |
| App se cierra al iniciar | Actualice a la última versión, reinicie el dispositivo |
| Resultados no se guardan | Verifique permisos de almacenamiento |

### Contactar Soporte

- Correo: support@voltai.app
- Sitio Web: https://voltai.app/support

---

## Especificaciones Técnicas

### Motor de Cálculo

- **Estándar**: Edición NEC 2023
- **Tablas**: 430.250, 310.16, 250.122
- **Precisión**: Valores redondeados a requisitos estándar del NEC

### Motor de IA

- **Generación de Procedimientos**: Basada en requisitos de artículos del NEC
- **Validación**: Cruzada con tablas del código
- **Lenguaje**: Generación de lenguaje natural para procedimientos

### Almacenamiento de Datos

- **Local**: Preferencias de usuario, cálculos recientes
- **Nube**: (Opcional) Respaldo y sincronización con Firebase
- **Privacidad**: No se comparten datos personales sin consentimiento

---

## Información de Versión

**Versión VOLT.AI**: 1.0.0  
**Edición NEC**: 2023  
**Última Actualización**: Febrero 2026

---

*© 2026 VOLT.AI. Todos los derechos reservados.*  
*National Electrical Code® y NEC® son marcas registradas de la National Fire Protection Association (NFPA).*
