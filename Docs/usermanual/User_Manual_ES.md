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
   - [Análisis de Planos](#análisis-de-planos)
5. [Configuración](#configuración)
6. [Entendiendo los Resultados](#entendiendo-los-resultados)
7. [Cuenta y Seguridad](#cuenta-y-seguridad)
8. [Seguridad y Cumplimiento](#seguridad-y-cumplimiento)
9. [Solución de Problemas](#solución-de-problemas)
10. [Especificaciones Técnicas](#especificaciones-técnicas)

---

## Introducción

VOLT.AI es una aplicación profesional de cálculos eléctricos diseñada para electricistas, ingenieros eléctricos y contratistas. La aplicación proporciona cálculos conformes al NEC 2023 para circuitos de motores, alimentadores y análisis de caída de tensión, con documentación procedimental generada por IA.

### Características Principales

- **Conforme al NEC 2023**: Todos los cálculos siguen el Código Eléctrico Nacional edición 2023
- **Soporte Multi-idioma**: Disponible en Inglés, Español y Francés
- **Procedimientos Generados por IA**: Guías paso a paso basadas en artículos del NEC
- **Análisis de Planos**: Superposición de cálculos NEC con visión por computadora para diagramas cargados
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

Ejecute cálculos de demanda según los Artículos 215/220 con dimensionamiento automático de conductores, neutro y protección.

#### Parámetros de Entrada

| Parámetro | Opciones | Descripción |
|-----------|----------|-------------|
| **Carga Total (kVA)** | Entrada numérica | Suma de cargas conectadas o rellenada automáticamente desde escaneos. |
| **Categoría de Carga** | General, Residencial, Iluminación | Aplica los factores de demanda NEC correspondientes y el multiplicador de carga continua. |
| **Carga Continua** | Activado / Desactivado | Añade el 125% cuando la carga es continua. |
| **Voltaje y Fase** | 120/208/240/277/480 V • 1Ø / 3Ø | Define los amperes base que impulsan la selección de ampacidad. |
| **Tipo de Aislante** | THHN, THWN-2, XHHW-2 | Selecciona la columna adecuada de la Tabla 310.16. |
| **Tipo de Conduit** | EMT, PVC, IMC | Referencia para dimensionar conduit y advertencias de llenado/derating. |

#### Resultados del Cálculo

1. Corriente base y corriente ajustada por demanda con multiplicadores del Art. 215.2.
2. Tamaño recomendado de conductor y neutro según Tabla 310.16.
3. Dispositivo de protección (OCPD) sugerido conforme a los Art. 240 y 215.
4. Tamaño del conductor de puesta a tierra (EGC) basado en la Tabla 250.122.
5. Resumen de configuración de conductores y calibre de conduit.
6. Reporte PDF exportable con citas NEC/NFPA y el nuevo bloque de divulgación legal.

### Análisis de Caída de Tensión

Dimensione conductores de derivaciones o alimentadores para cumplir con las notas informativas de los FPN 210.19(A) y 215.2(A)(3).

#### Parámetros de Entrada

| Parámetro | Opciones | Descripción |
|-----------|----------|-------------|
| **Tipo de Carga** | Amps, kVA, kW, HP | Modela cargas de distribución, iluminación o motores sin conversiones manuales. |
| **Valor de Carga** | Entrada numérica | Validación automática para asegurar valores positivos. |
| **Voltaje y Fase** | 120/208/240/277/480 V • 1Ø / 3Ø | Determina constantes de impedancia y factor de fase. |
| **Longitud del Conductor** | Conmutador pies/metros | Incluye la distancia de ida y vuelta con un switch de unidades en pantalla. |
| **Porcentaje Permitido** | Slider 1–8% con atajos 3%/5% | Se alinea con las notas informativas para derivaciones y alimentadores. |
| **Auto Dimensionar Conductores** | Activado por defecto | Al desactivar, evalúa un AWG específico desde la lista desplegable. |
| **Aislante y Conduit** | THHN/THWN/XHHW • EMT/PVC/IMC | Ajusta las constantes de resistencia y las notas de instalación. |

#### Resultados del Cálculo

1. Caída de tensión calculada (volts y porcentaje) comparada con el límite permitido.
2. Indicador de estado (Cumple / Requiere atención) con conductor recomendado.
3. Tabla comparativa con múltiples tamaños AWG.
4. Procedimiento generado por IA con referencias NEC para la instalación.
5. Reporte PDF con el bloque de divulgación y recordatorio de firma profesional.

### Análisis de Planos

Cree una revisión digital de diagramas unifilares, tableros o bocetos de campo y reciba sugerencias de dimensionamiento NEC enriquecidas con visión por computadora.

#### Flujo de Carga y Escaneo

1. Abra **Proyectos → Análisis de Planos** y cargue un PDF/JPG/PNG o capture una foto.
2. Cuando el archivo se guarda en Firebase Storage, la función en la nube **parseUnifilarDiagramV2** extrae entidades (disyuntores, alimentadores, conductores, notas).
3. Cada entidad se enriquece con disyuntores, conductores, EGC, llenado de conduit y estimaciones de caída de tensión cuando existe suficiente contexto.
4. Los resultados se transmiten al panel del proyecto mostrando atributos y un bloque resaltado **CÁLCULOS NEC**.
5. Toque **Re-analizar** para volver a ejecutar la función después de actualizar el archivo sin recargarlo.

#### Visualización de Datos

- **Estado y Completitud**: Puntaje automático que indica si requiere revisión manual.
- **Tarjetas de Entidad**: Texto extraído, dimensionamiento NEC y porcentaje de confianza.
- **Campos Faltantes**: Lista de datos ausentes (longitud, etiqueta del breaker, etc.).
- **Ver Original**: Abre el archivo fuente para verificación visual.

#### Mejores Prácticas

- Use capturas planas con buena iluminación y al menos 8 MP.
- Anote longitudes de conductores para desbloquear sugerencias de caída de tensión.
- Elimine escaneos obsoletos con el botón **Eliminar** para mantener limpio el proyecto.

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

----

## Cuenta y Seguridad

VOLT.AI requiere autenticación segura antes de cualquier interacción con la nube.

- **Inicio de sesión con Google**: Compatible con cuentas corporativas.
- **Persistencia de sesión**: En móviles se mantiene tras reiniciar; si cierra sesión manualmente, volverá al flujo de bienvenida.
- **Seguridad Firebase**: Reglas de Firestore y Storage limitan la lectura/escritura al propietario (UID autenticado).
- **Re-autenticación manual**: Si falla la renovación en segundo plano, regrese a Bienvenida y vuelva a iniciar sesión.
- **Residencia de datos**: Los proyectos y planos residen en el proyecto Firebase `voltai-e42e7` (us-central1).

---

## Seguridad y Cumplimiento

### Descargos de Responsabilidad Importantes

⚠️ **ADVERTENCIA**: Esta aplicación es solo una ayuda de cálculo. Siempre verifique todos los cálculos y consulte con un ingeniero eléctrico licenciado o inspector antes de la instalación.

- Todos los cálculos siguen los estándares del NEC 2023
- Las enmiendas locales pueden variar del NEC
- Siempre consulte con su Autoridad Competente (AHJ)
- Las condiciones de campo pueden requerir ajustes
- Los reportes técnicos son informativos hasta que un ingeniero eléctrico profesional licenciado los revise y firme

### Cumplimiento del Código

VOLT.AI hace referencia a las siguientes tablas y artículos del NEC:

- **Tabla 430.250**: Corrientes a plena carga para motores
- **Tabla 310.16**: Ampacidades de conductores
- **Tabla 250.122**: Dimensionamiento del conductor de puesta a tierra
- **Artículo 430**: Motores y controladores de motores
- **Artículo 310**: Conductores para cableado general

### PDF y Declaraciones de Campo

Todos los PDF exportados incluyen ahora un bloque de "Divulgación Legal y de Campo" que enfatiza:

- Las dimensiones deben validarse con un ingeniero licenciado y el AHJ antes de construir.
- Las enmiendas locales y las especificaciones de los fabricantes pueden cambiar la selección final.
- Las condiciones de campo (agrupamiento, temperatura ambiente, armónicos) pueden requerir factores de ajuste.
- Se deben cumplir las prácticas de NFPA 70E: desenergizar, verificar ausencia de voltaje y utilizar EPP adecuada antes de trabajar.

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
| Análisis de planos sin cálculos | Pulse **Re-analizar** en el panel del escaneo o suba una foto más nítida |
| El nuevo ícono no aparece | Desinstale la versión anterior antes de instalar el APK actualizado |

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

**Versión VOLT.AI**: 1.1.0  
**Edición NEC**: 2023  
**Última Actualización**: Marzo 2026

---

*© 2026 VOLT.AI. Todos los derechos reservados.*  
*National Electrical Code® y NEC® son marcas registradas de la National Fire Protection Association (NFPA).*
