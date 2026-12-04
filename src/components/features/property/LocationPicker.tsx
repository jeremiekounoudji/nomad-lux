import React from 'react';
import { MapContainer, TileLayer, CircleMarker, useMapEvents } from 'react-leaflet';

interface LocationPickerProps {
  lat: number;
  lng: number;
  onChange: (coords: { lat: number; lng: number }) => void;
  className?: string;
}

const DEFAULT_CENTER: [number, number] = [6.1375, 1.2123]; // Lomé
const HAS_POSITION_ZOOM = 14;
const DEFAULT_ZOOM = 6;

const ClickHandler: React.FC<{ onChange: LocationPickerProps['onChange'] }> = ({ onChange }) => {
  useMapEvents({
    click(e) {
      onChange({ lat: e.latlng.lat, lng: e.latlng.lng });
    },
  });
  return null;
};

/** Click-to-place map picker. Uses a circle marker so no marker image assets are needed. */
const LocationPicker: React.FC<LocationPickerProps> = ({ lat, lng, onChange, className = '' }) => {
  const hasPosition = Number.isFinite(lat) && Number.isFinite(lng) && (lat !== 0 || lng !== 0);
  const center: [number, number] = hasPosition ? [lat, lng] : DEFAULT_CENTER;

  return (
    <div className={`h-72 w-full overflow-hidden rounded-lg border border-gray-200 ${className}`}>
      <MapContainer
        key={hasPosition ? `${lat.toFixed(4)}:${lng.toFixed(4)}` : 'default'}
        center={center}
        zoom={hasPosition ? HAS_POSITION_ZOOM : DEFAULT_ZOOM}
        scrollWheelZoom
        style={{ height: '100%', width: '100%' }}
      >
        <TileLayer
          attribution="&copy; OpenStreetMap contributors"
          url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
        />
        <ClickHandler onChange={onChange} />
        {hasPosition && (
          <CircleMarker
            center={[lat, lng]}
            radius={10}
            pathOptions={{ color: '#2563eb', fillOpacity: 0.7 }}
          />
        )}
      </MapContainer>
    </div>
  );
};

export default LocationPicker;
