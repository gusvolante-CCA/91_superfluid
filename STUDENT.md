ENTREGA — 91_superfluid (Superfluid EUR Streaming)
Alumno

Nombre: GUSTAVO C. VOLANTE
CodeCrypto Academy — Máster Ingeniero Blockchain 360°
Trabajo: Entrega 5 — 91_superfluid_Feb26

Objetivo
Aplicación de streaming de dinero en tiempo real usando el protocolo Superfluid sobre un fork de Ethereum Mainnet.
La solución implementa:

    Deploy de un token ERC20 propio (EUR)
    Creación de un Super Token (EURx) a partir de EUR
    Aplicación Web (Next.js) que permite:
        Upgrade de EUR → EURx
        Crear streams a destinatarios (2000 EUR/mes)
        Pausar / Reanudar streams
        Visualizar balances en tiempo real

Nota importante — SIN MetaMask
No se utiliza MetaMask ni wallet externa.

La aplicación firma transacciones con una cuenta local de Anvil (simulación tipo wallet) utilizando una private key de desarrollo, exclusivamente para entorno local.

Requisitos
    - Node.js 18+
    - Foundry (forge, anvil)
    - Git
    - API Key de Alchemy (para fork de Ethereum Mainnet)

Instalación
    git clone <TU_REPO_PUBLICO>
    cd 91_superfluid

    cd sc
    forge install
    cd ..

    cd web
    npm install
    cd ..

Configuración
1) Obtener Alchemy API Key
Para poder forkar Ethereum Mainnet se necesita un endpoint válido de Alchemy.
Pasos:
    -Crear cuenta en https://www.alchemy.com/
    -Crear una App para Ethereum Mainnet
    -Copiar el endpoint HTTP, que tendrá el formato:
        https://eth-mainnet.g.alchemy.com/v2/<TU_API_KEY>
Alternativamente puede copiarse el cURL de un request desde el dashboard y extraer la URL base.

2) (Opcional) Crear archivo de entorno para la Web
Crear archivo:
    web/.env.local
Contenido:
    NEXT_PUBLIC_ANVIL_RPC_URL=http://127.0.0.1:8545

Este archivo:
    Permite que la web se conecte al RPC local
    No se sube al repositorio público

Ejecución (pasos exactos)
Paso 1 — Levantar Anvil con fork de Mainnet
Abrir una terminal y ejecutar:
anvil --chain-id 31337 --fork-url "https://eth-mainnet.g.alchemy.com/v2/<TU_API_KEY>"

Esto levanta un nodo local en: http://127.0.0.1:8545

Anvil mostrará 10 cuentas con ETH de prueba.

Paso 2 — Deploy de contratos
Desde la raíz del proyecto:
./deploy.h
Este script realiza automáticamente: Deploy del contrato Euro (ERC20)
Mint de 10.000.000 EUR a la cuenta principal de Anvil
Creación del Super Token EURx
Extracción automática de direcciones desde el output

Actualización automática de: web/src/config/web3.ts

Validando que:
Las direcciones tengan formato válido
No haya espacios dentro de las comillas
Si Anvil se reinicia, se debe volver a ejecutar ./deploy.sh.

Paso 3 — Iniciar la aplicación Web
cd web
npm run dev

Abrir en el navegador: http://localhost:3000

Uso de la Aplicación
1) Upgrade EUR → EURx
Para poder hacer streaming:
    -Ingresar cantidad (ejemplo: 5000)
    -Click en "Upgrade"
    -Confirmar approve
    -Confirmar upgrade
Ahora el usuario posee EURx listos para streaming.

2) Crear un Stream
    -Ingresar address destinataria (puede usarse otra cuenta de Anvil)
    -Click en "Agregar"
Se crea automáticamente un flujo de: 2000 EUR / mes

3) Visualización en tiempo real
El balance del destinatario se actualiza cada 5 segundos mostrando el flujo continuo.

4) Pausar / Reanudar
El flujo puede pausarse o reanudarse desde la interfaz.

## Estructura del Proyecto
91_superfluid/
├── sc/
│   ├── src/
│   │   └── Euro.sol
│   ├── script/
│   │   └── DeployAll.s.sol
│   ├── test/
│   └── foundry.toml
├── web/
│   └── src/
│       ├── app/
│       ├── components/
│       ├── lib/
│       └── config/
│           └── web3.ts
├── deploy.sh
└── STUDENT.md

## Consideraciones Técnicas
Red local: Chain ID 31337
Fork: Ethereum Mainnet vía Alchemy
Superfluid Host y Factory obtenidos desde el fork
Firma local mediante private key de Anvil
Validación estricta de addresses en script de deploy
No se requieren wallets externas

## Estado del Proyecto
Deploy automático funcional
Integración Superfluid operativa
Upgrade y streaming verificados
Web actualiza balances en tiempo real
Proyecto listo para evaluación
-----------
Proyección de Aplicación (Escenario Conceptual)

La arquitectura implementada permite extender el modelo hacia aplicaciones reales de economía en tiempo real, donde el pago no ocurre por evento, sino por uso continuo medido en tiempo.

Algunos escenarios viables:

1️⃣ Educación Digital On-Demand

Plataformas donde:
El alumno paga únicamente mientras consume contenido.
El pago se detiene automáticamente al cerrar la clase.
Se elimina el modelo de suscripción fija mensual.
Se permite monetización directa del creador sin intermediarios.

Esto habilita:
Micro-pagos por minuto de clase.
Tutorías 1:1 con facturación en tiempo real.
Streaming educativo sin fricción de pago.

2️⃣ Consumo de Contenido Multimedia

Arquitectura aplicable a:
-Audio
-Video
-Libros digitales
-Software bajo demanda
-Modelo posible:
-Pago por segundo o minuto de reproducción.
-Flujo que se detiene automáticamente si el usuario pausa.
-Liquidación directa entre consumidor y creador.

Este enfoque:
-Reduce costos de intermediación.
-Permite modelos híbridos (gratuito + premium en tiempo real).
-Introduce trazabilidad y transparencia de ingresos.

3️⃣ Economía Machine-to-Machine (IoT)

Casos avanzados:
Pago por consumo energético en tiempo real.
Pago por ancho de banda.
Monetización automática entre dispositivos.

## Reflexión Técnica
El uso de Superfluid demuestra que:
-No se requiere ejecutar múltiples transacciones para cada pago.
-El flujo constante elimina fricción operativa.
-Se reduce el costo administrativo de liquidaciones periódicas.
-Se habilita un modelo financiero programable.

Este proyecto implementa la base técnica necesaria para escalar hacia sistemas de economía continua, manteniendo una arquitectura simple y auditables.