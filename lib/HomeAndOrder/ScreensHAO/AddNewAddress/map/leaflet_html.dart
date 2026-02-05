String leafletHtml(String markerBase64, int radiusInMeters) {
  return '''
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<title>Shop Map</title>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"/>
<style>
  html,body,#map{height:100%;margin:0;padding:0;}
  .custom-marker {
    background: linear-gradient(135deg, #7C3AED 0%, #6D28D9 100%);
    width: 40px;
    height: 40px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    color: white;
    font-weight: bold;
    font-size: 20px;
    border: 3px solid white;
    box-shadow: 0 2px 8px rgba(0,0,0,0.3);
  }
</style>
</head>
<body>
<div id="map"></div>

<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
  var map;

  var radiusCircle = null;
  var shopLayerGroup = null; // PHASE B: Layer group for shop markers
  
  // FIX: Store current location for radius updates without moving map
  var currentLat = 0;
  var currentLng = 0;

  // PHASE 1: Use marker asset from Flutter assets as base64
  var mechanicPinIcon = L.icon({
    iconUrl: 'data:image/png;base64,$markerBase64',
    iconSize: [36, 42],
    iconAnchor: [18, 42],
    popupAnchor: [0, -42]
  });

  function init(lat, lng) {
    currentLat = lat;
    currentLng = lng;
    map = L.map('map').setView([lat, lng], 13);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '&copy; OpenStreetMap contributors'
    }).addTo(map);

    // FIX: Use a normal blue location pin icon instead of a filled circle for current location
    // OLD: was a filled blue circle SVG
    // FIX: changed to standard pin icon (base64 encoded blue pin)
    L.marker([lat, lng], {
      title: "Your Location",
      icon: L.icon({
        iconUrl: 'data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIzMiIgaGVpZ2h0PSI0MCIgdmlld0JveD0iMCAwIDMyIDQwIj48cGF0aCBkPSJNMTYgMEMxMi4xNCAwIDkgMy4xNCA5IDcuNWMwIDUuMjUgNyAxNi43NSA3IDE2Ljc1czctMTEuNSA3LTE2Ljc1QzIzIDMuMTQgMTkuODYgMCAxNiAweiIgZmlsbD0iIzJCOUZGMCIgc3Ryb2tlPSJ3aGl0ZSIgc3Ryb2tlLXdpZHRoPSIxLjUiLz48Y2lyY2xlIGN4PSIxNiIgY3k9IjcuNSIgcj0iMi41IiBmaWxsPSJ3aGl0ZSIvPjwvc3ZnPg==',
        iconSize: [32, 40],
        iconAnchor: [16, 40],
        popupAnchor: [0, -40]
      })
    }).addTo(map)
      .bindPopup("Your Location");

    // FIX: Draw radius circle (default 5km = 5000m)
    // FIX: bind to current radius from Flutter state (calculate in meters)
    updateRadiusCircle(lat, lng, $radiusInMeters);

    // TASK: Add auto-locate button to recenter map to current location
    var locateBtn = L.control({position: 'topleft'});
    locateBtn.onAdd = function(map) {
      var div = L.DomUtil.create('div', 'leaflet-bar leaflet-control');
      div.style.background = 'white';
      div.style.width = '32px';
      div.style.height = '32px';
      div.style.borderRadius = '4px';
      div.style.display = 'flex';
      div.style.alignItems = 'center';
      div.style.justifyContent = 'center';
      div.style.cursor = 'pointer';
      div.style.boxShadow = '0 2px 6px rgba(0,0,0,0.25)';
      div.innerHTML = '<span style="font-size:18px;">📍</span>';
      L.DomEvent.disableClickPropagation(div);
      div.onclick = function() {
        map.setView([currentLat, currentLng], 15);
        updateRadiusCircle(currentLat, currentLng, $radiusInMeters);
        sendCoords(currentLat, currentLng);
      };
      return div;
    };
    locateBtn.addTo(map);

    // PHASE B: Initialize shop layer group for markers (will be populated from Flutter)
    if (shopLayerGroup) {
      map.removeLayer(shopLayerGroup);
    }
    shopLayerGroup = L.layerGroup().addTo(map);

    // NEW: Map tap handler for location selection
    map.on('click', function(e) {
      var lat = e.latlng.lat.toFixed(6);
      var lng = e.latlng.lng.toFixed(6);
      
      // FIX: Update stored location for radius updates
      currentLat = lat;
      currentLng = lng;
      
      // Update current location marker position
      map.eachLayer(function(layer) {
        if (layer instanceof L.Marker && layer.getPopup() && layer.getPopup().getContent() === 'Your Location') {
          map.removeLayer(layer);
        }
      });
      
      // FIX: Use a normal blue location pin icon instead of a filled circle for current location
      L.marker([lat, lng], {
        title: "Your Location",
        icon: L.icon({
          iconUrl: 'data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIzMiIgaGVpZ2h0PSI0MCIgdmlld0JveD0iMCAwIDMyIDQwIj48cGF0aCBkPSJNMTYgMEMxMi4xNCAwIDkgMy4xNCA5IDcuNWMwIDUuMjUgNyAxNi43NSA3IDE2Ljc1czctMTEuNSA3LTE2Ljc1QzIzIDMuMTQgMTkuODYgMCAxNiAweiIgZmlsbD0iIzJCOUZGMCIgc3Ryb2tlPSJ3aGl0ZSIgc3Ryb2tlLXdpZHRoPSIxLjUiLz48Y2lyY2xlIGN4PSIxNiIgY3k9IjcuNSIgcj0iMi41IiBmaWxsPSJ3aGl0ZSIvPjwvc3ZnPg==',
          iconSize: [32, 40],
          iconAnchor: [16, 40],
          popupAnchor: [0, -40]
        })
      }).addTo(map)
        .bindPopup("Your Location");
      
      // FIX: Update radius circle to new location with current radius
      updateRadiusCircle(lat, lng, $radiusInMeters);
      
      // Send coordinates back to Flutter
      sendCoords(lat, lng);
    });
  }

  function updateRadiusCircle(lat, lng, radiusMeters) {
    if (radiusCircle) {
      map.removeLayer(radiusCircle);
    }
    
    radiusCircle = L.circle([lat, lng], {
      radius: radiusMeters,
      color: '#7C3AED',
      weight: 2,
      opacity: 0.6,
      fill: true,
      fillColor: '#7C3AED',
      fillOpacity: 0.1
    }).addTo(map);
  }

  // FIX: Update radius circle without changing location (for immediate radius updates)
  function setRadiusOnly(radiusMeters) {
    updateRadiusCircle(currentLat, currentLng, radiusMeters);
  }

  // PHASE B: Render shop markers from Flutter data
  function renderShopMarkers(shops) {
    // PHASE B: Remove old markers
    if (shopLayerGroup) {
      map.removeLayer(shopLayerGroup);
    }
    shopLayerGroup = L.layerGroup().addTo(map);

    // Add new markers
    shops.forEach(function(shop, index) {
      var lat = shop.latitude;
      var lng = shop.longitude;
      var name = shop.name || 'Shop';
      
      if (lat && lng) {
        var shopMarker = L.marker([lat, lng], {
          icon: mechanicPinIcon,
          title: name
        }).addTo(shopLayerGroup);

        shopMarker.bindPopup(name);

        shopMarker.on('click', function() {
          sendShopSelected(index);
          map.setView([lat, lng], 15);
        });
      }
    });
  }

  function sendShopSelected(index) {
    if (window.flutter_inject) {
      window.flutter_inject.postMessage(JSON.stringify({
        type: 'shop_selected',
        index: index
      }));
    }
  }

  function sendCoords(lat, lng) {
    if (window.flutter_inject) {
      window.flutter_inject.postMessage(JSON.stringify({
        lat: lat.toFixed(6),
        lng: lng.toFixed(6)
      }));
    }
  }

  // NEW: Expose map panning function for card tap handling
  function panToShop(lat, lng) {
    if (map) {
      map.setView([lat, lng], 15);
    }
  }
</script>
</body>
</html>
''';
}
