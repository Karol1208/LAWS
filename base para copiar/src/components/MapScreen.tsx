import { MapContainer, TileLayer, Marker, Popup, Polyline, useMap } from 'react-leaflet';
import 'leaflet/dist/leaflet.css';
import L from 'leaflet';
import { useEffect, useState } from 'react';
import { Navigation, AlertTriangle, RefreshCw } from 'lucide-react';

// Fix for default marker icons in react-leaflet
delete (L.Icon.Default.prototype as any)._getIconUrl;
L.Icon.Default.mergeOptions({
  iconRetinaUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.7.1/images/marker-icon-2x.png',
  iconUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.7.1/images/marker-icon.png',
  shadowUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.7.1/images/marker-shadow.png',
});

const customTruckIcon = new L.Icon({
  iconUrl: 'https://raw.githubusercontent.com/pointhi/leaflet-color-markers/master/img/marker-icon-2x-red.png',
  shadowUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.7.1/images/marker-shadow.png',
  iconSize: [25, 41],
  iconAnchor: [12, 41],
  popupAnchor: [1, -34],
  shadowSize: [41, 41]
});

const customFlagIcon = new L.Icon({
  iconUrl: 'https://raw.githubusercontent.com/pointhi/leaflet-color-markers/master/img/marker-icon-2x-green.png',
  shadowUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.7.1/images/marker-shadow.png',
  iconSize: [25, 41],
  iconAnchor: [12, 41],
  popupAnchor: [1, -34],
  shadowSize: [41, 41]
});

// Ponta da Madeira approximate coordinates
const DESTINATION: [number, number] = [-2.5550, -44.3750];
const INITIAL_POSITION: [number, number] = [-2.5650, -44.3650]; // Simulated start

function MapUpdater({ center }: { center: [number, number] }) {
  const map = useMap();
  useEffect(() => {
    map.setView(center, map.getZoom());
  }, [center, map]);
  return null;
}

export default function MapScreen() {
  const [currentPosition, setCurrentPosition] = useState<[number, number]>(INITIAL_POSITION);
  const [route, setRoute] = useState<[number, number][]>([]);
  const [loadingRoute, setLoadingRoute] = useState(false);
  const [alerts, setAlerts] = useState<string[]>([]);

  const fetchRoute = async (start: [number, number], end: [number, number]) => {
    setLoadingRoute(true);
    try {
      // Using public OSRM for the prototype
      const response = await fetch(`https://router.project-osrm.org/route/v1/driving/${start[1]},${start[0]};${end[1]},${end[0]}?geometries=geojson`);
      const data = await response.json();
      
      if (data.routes && data.routes.length > 0) {
        const coordinates = data.routes[0].geometry.coordinates;
        // OSRM returns [lng, lat], Leaflet needs [lat, lng]
        const latLngs: [number, number][] = coordinates.map((c: number[]) => [c[1], c[0]]);
        setRoute(latLngs);
      }
    } catch (error) {
      console.error("Error fetching route:", error);
    } finally {
      setLoadingRoute(false);
    }
  };

  useEffect(() => {
    fetchRoute(currentPosition, DESTINATION);

    // Simulate real-time WebSocket interdiction alerts
    const interval = setInterval(() => {
      const newAlert = `Via interditada detectada às ${new Date().toLocaleTimeString()}. Recalculando rota...`;
      setAlerts(prev => [newAlert, ...prev].slice(0, 3));
      
      // Simulate moving slightly to force a recalculation
      setCurrentPosition(prev => [prev[0] + 0.0005, prev[1] - 0.0005]);
    }, 15000);

    return () => clearInterval(interval);
  }, []);

  // Recalculate route when position changes significantly
  useEffect(() => {
    fetchRoute(currentPosition, DESTINATION);
  }, [currentPosition]);

  return (
    <div className="flex flex-col h-screen bg-bg-deep text-text-main font-main overflow-hidden">
      {/* Header */}
      <header className="h-[60px] bg-bg-surface border-b border-border-color flex items-center justify-between px-6 z-[100]">
        <div className="flex items-center gap-3">
          <div className="w-8 h-8 bg-primary rounded-md grid place-items-center text-white font-bold">V</div>
          <div>
            <h1 className="text-base font-bold text-white leading-tight">PORTO NAV</h1>
            <p className="text-[10px] text-text-dim leading-tight">MVP PONTA DA MADEIRA</p>
          </div>
        </div>
        <div className="flex items-center gap-5">
          <div className="hidden md:flex items-center gap-2 text-xs text-text-dim">
            <div className="w-2 h-2 rounded-full bg-success shadow-[0_0_8px_var(--color-success)]"></div>
            OSRM: ONLINE
          </div>
          <button 
            onClick={() => fetchRoute(currentPosition, DESTINATION)}
            className="w-11 h-11 rounded-full bg-bg-surface border border-border-color text-text-main grid place-items-center cursor-pointer hover:bg-bg-accent transition-colors"
            title="Recalcular Rota"
          >
            <RefreshCw className={`w-5 h-5 ${loadingRoute ? 'animate-spin' : ''}`} />
          </button>
        </div>
      </header>

      {/* Main Content */}
      <div className="flex-1 relative flex flex-col md:flex-row overflow-hidden">
        
        {/* Sidebar for Alerts (Desktop) / Overlay (Mobile) */}
        <div className="w-full md:w-[280px] bg-bg-surface border-r border-border-color flex flex-col p-5 gap-5 z-[50] overflow-y-auto max-h-48 md:max-h-none">
          <div>
            <h2 className="text-[11px] uppercase tracking-[1px] text-text-dim mb-3 flex items-center gap-2">
              <AlertTriangle className="w-4 h-4 text-warning" />
              Eventos em Tempo Real
            </h2>
            
            <div className="flex flex-col gap-2">
              {alerts.length === 0 ? (
                <p className="text-xs text-text-dim italic">Nenhuma interdição reportada.</p>
              ) : (
                alerts.map((alert, idx) => (
                  <div key={idx} className="p-2.5 border-l-[3px] border-danger bg-[rgba(248,81,73,0.1)] rounded">
                    <div className="text-[13px] font-bold text-danger">Via Interditada</div>
                    <div className="text-[11px] text-text-main mt-1">{alert}</div>
                  </div>
                ))
              )}
            </div>
          </div>

          <div className="mt-auto hidden md:block bg-bg-accent border border-border-color rounded-lg p-4">
            <h3 className="text-[11px] uppercase tracking-[1px] text-text-dim mb-3">Telemetria Local</h3>
            <ul className="text-[11px] flex flex-col gap-1.5">
              <li className="flex justify-between"><span className="text-text-dim">GPS:</span> <span>Alta Precisão</span></li>
              <li className="flex justify-between"><span className="text-text-dim">OSRM:</span> <span>Conectado</span></li>
              <li className="flex justify-between"><span className="text-text-dim">WebSocket:</span> <span>Sincronizado</span></li>
            </ul>
          </div>
        </div>

        {/* Map Container */}
        <div className="flex-1 relative z-0 bg-[#0d1117]">
          <MapContainer 
            center={currentPosition} 
            zoom={14} 
            className="w-full h-full"
            zoomControl={false}
          >
            <TileLayer
              attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
              url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
            />
            
            <MapUpdater center={currentPosition} />

            {route.length > 0 && (
              <Polyline 
                positions={route} 
                color="var(--color-primary)" 
                weight={5} 
                opacity={0.8} 
              />
            )}

            <Marker position={currentPosition} icon={customTruckIcon}>
              <Popup>Veículo (Sua Posição)</Popup>
            </Marker>

            <Marker position={DESTINATION} icon={customFlagIcon}>
              <Popup>Destino (Pátio de Minério)</Popup>
            </Marker>
          </MapContainer>

          {/* Floating Action Button */}
          <button 
            className="absolute bottom-6 right-6 z-[1000] w-11 h-11 rounded-full bg-bg-surface border border-border-color text-text-main grid place-items-center shadow-lg hover:bg-bg-accent transition-colors"
            onClick={() => {
              setCurrentPosition(INITIAL_POSITION);
            }}
            title="Minha Localização"
          >
            <Navigation className="w-5 h-5 text-primary" />
          </button>
        </div>
      </div>

      {/* Footer */}
      <footer className="h-[32px] bg-bg-surface border-t border-border-color flex items-center justify-between px-6 text-[10px] text-text-dim z-[100]">
        <div>VALE S.A. • SISTEMA DE GESTÃO PORTUÁRIA</div>
        <div>MODO OFFLINE: DESATIVADO</div>
      </footer>
    </div>
  );
}
