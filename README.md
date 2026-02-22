# 91_superfluid — Superfluid EUR Streaming Application (CodeCrypto Academy)

Aplicación de streaming de dinero en tiempo real usando el protocolo **Superfluid**.
Permite enviar flujos continuos de tokens **EURx** a múltiples destinatarios a una tasa fija de **2000 EUR/mes**.

> ✅ Importante: **NO se usa MetaMask**. La app firma transacciones con una cuenta local de **Anvil** (simulación tipo wallet).

---
## 🎥 Video de Presentación

El video demostrativo del proyecto puede verse aquí:

🔗 https://www.loom.com/share/14264386764d4f07905bd31a1fec13e5

Duración: 3,53 minutos  
Incluye: explicación de arquitectura, deploy automático y demo funcional en vivo.

---
## Requisitos Previos

- Node.js 18+ y npm
- Foundry (forge, anvil)
- Git
- Alchemy API Key (para fork de mainnet)

---

## Instalación

1) **Clonar el repositorio**
```bash
git clone <TU_REPO_PUBLICO>
cd 91_superfluid

Instalar dependencias de smart contracts

cd sc
forge install
cd ..


Instalar dependencias de la web app

cd web
npm install
cd ..

Configuración
1) Obtener Alchemy API Key (y la URL correcta)

Necesitás un endpoint de Ethereum Mainnet en Alchemy para hacer el fork con Anvil.

Opción simple (recomendada): usar la URL HTTPS del endpoint:

https://eth-mainnet.g.alchemy.com/v2/<TU_ALCHEMY_KEY>


Dónde conseguirlo en Alchemy:

Entrá al Dashboard de Alchemy

Seleccioná tu App de Ethereum Mainnet

Copiá el endpoint (HTTP) o copiá el cURL de un request y de ahí extraés la URL base

Nota: para el fork, Anvil necesita la URL del endpoint, no el comando curl completo.

2) Variables de entorno para la web (opcional pero recomendado)

Crear archivo web/.env.local:

NEXT_PUBLIC_ANVIL_RPC_URL=http://127.0.0.1:8545


📌 Este archivo lo usa la app web para conectarse al RPC local (Anvil).
✅ No se sube al repo público (debe estar ignorado por git).

Ejecución del Proyecto (localhost)
Paso 1: Levantar Anvil con fork de mainnet

Terminal 1 (en cualquier carpeta):

anvil --chain-id 31337 --fork-url "https://eth-mainnet.g.alchemy.com/v2/<TU_ALCHEMY_KEY>"

Anvil levanta un nodo local en:

http://127.0.0.1:8545

y muestra 10 cuentas con ETH de prueba.

Paso 2: Deploy de contratos + autoupdate de web3.ts

Terminal 2 (desde la raíz del proyecto):

./deploy.sh


Este script:

Despliega el contrato Euro (ERC20)

Mintea 10,000,000 EUR a la cuenta principal de Anvil

Crea el Super Token EURx usando la factory de Superfluid (del fork)

Extrae automáticamente las direcciones del output

Actualiza web/src/config/web3.ts sin espacios dentro de las comillas

✅ Output esperado (similar):

Euro token deployed at: 0x...
EURx Super Token created at: 0x...
✅ web3.ts updated successfully!

Si reiniciás Anvil, las direcciones cambian: tenés que correr ./deploy.sh otra vez.

Paso 3: Iniciar la web

## Terminal 3:

cd web
npm run dev

Abrí: http://localhost:3000 (o el puerto que indique Next si 3000 está ocupado)

Uso de la Aplicación
## 1) Upgrade EUR → EURx
Para poder hacer streaming, primero convertís EUR (ERC20 normal) a EURx (Super Token):
En “Upgrade EUR a EURx”
Ingresá cantidad (ej: 5000)
Click en “Upgrade”
Esperá confirmación de approve + upgrade

## 2) Agregar destinatario y crear stream
En “Agregar Destinatario”
Pegá una address (podés usar otra cuenta de Anvil)
Click “Agregar”
El sistema crea automáticamente un stream a 2000 EUR/mes.

## Cuentas de Anvil sugeridas:
(0) 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 
(1) 0x70997970C51812dc3A010C7d01b50e0d17dc79C8 
(2) 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC 
(3) 0x90F79bf6EB2c4f870365E785982E1f101E93b906 
(4) 0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65 
(5) 0x9965507D1a55bcC2695C58ba16FB37d819B0A4dc 
(6) 0x976EA74026E726554dB657fA54763abd0C3a0aa9 
(7) 0x14dC79964da2C08b23698B3D3cc7Ca32193d9955 
(8) 0x23618e81E3f5cdF7f54C3d65f7FBc0aBf5B21E8f 
(9) 0xa0Ee7A142d267C1f36714E4a8F75612F20a79720 

## 3) Ver balance en tiempo real
El balance del destinatario se actualiza cada 5 segundos mostrando el flujo.

## 4) Pausar / Reanudar streams
Pausar: detiene el flujo
Reanudar: continúa el flujo

## Estructura del Proyecto
91_superfluid/
├── sc/                          # Smart contracts (Foundry)
│   ├── src/                     # Euro.sol (ERC20)
│   ├── script/                  # Deploy scripts (DeployAll)
│   ├── test/                    # Tests
│   └── foundry.toml
├── web/                         # Next.js App
│   └── src/
│       ├── app/
│       ├── components/          # Dashboard.tsx
│       ├── lib/                 # superfluid.ts
│       └── config/              # web3.ts (addresses)
└── deploy.sh                    # Deploy + update web3.ts

##Troubleshooting
Error 401 “Must be authenticated!”
Tu endpoint de Alchemy es inválido o no estás usando una API key real.
Probalo así:

curl -s "https://eth-mainnet.g.alchemy.com/v2/<TU_ALCHEMY_KEY>" \
  -H "content-type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"eth_blockNumber","params":[]}'

## Port 8545 ocupado (Windows)
Tenés otro Anvil corriendo. Cerralo y volvé a ejecutar el fork.
Si reiniciás Anvil
Siempre repetí:
anvil --chain-id 31337 --fork-url "https://eth-mainnet.g.alchemy.com/v2/TU_KEY_REAL"


./deploy.sh

cd web && npm run dev

## Tecnologías
Solidity 0.8.x
Foundry
OpenZeppelin
Next.js + React
ethers.js
Superfluid SDK