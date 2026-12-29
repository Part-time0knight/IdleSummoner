(function () {
  "use strict";

  const TILE_SIZE = 16;
  const FORMAT = "idle-summoner-tilemap";
  const VERSION = 1;
  const DEFAULT_WIDTH = 19;
  const DEFAULT_HEIGHT = 9;
  const MIN_MAP = 1;
  const MAX_MAP = 128;
  const MIN_ZOOM = 1;
  const MAX_ZOOM = 8;
  const PALETTE_SCALE = 3;
  const PANEL_MIN_WIDTH = 180;
  const PANEL_MAX_WIDTH = 720;
  const PANEL_DEFAULT_WIDTH = 260;
  const PANEL_WIDTH_KEY = "idle-summoner-map-editor-palette-width";
  const DEFAULT_TILESET_IMAGE = "assets/dungeon/character and tileset/Dungeon_Tileset.png";
  const DEFAULT_TILESET_CANDIDATES = [
    "../../assets/dungeon/character and tileset/Dungeon_Tileset.png",
    "/assets/dungeon/character and tileset/Dungeon_Tileset.png",
    DEFAULT_TILESET_IMAGE,
  ];

  const els = {
    status: document.getElementById("status"),
    toolBrush: document.getElementById("tool-brush"),
    toolGroup: document.getElementById("tool-group"),
    toolEraser: document.getElementById("tool-eraser"),
    undo: document.getElementById("btn-undo"),
    redo: document.getElementById("btn-redo"),
    btnNew: document.getElementById("btn-new"),
    btnOpen: document.getElementById("btn-open"),
    btnSave: document.getElementById("btn-save"),
    fileJson: document.getElementById("file-json"),
    zoomOut: document.getElementById("btn-zoom-out"),
    zoomIn: document.getElementById("btn-zoom-in"),
    zoomLabel: document.getElementById("zoom-label"),
    chkGrid: document.getElementById("chk-grid"),
    btnLoadTileset: document.getElementById("btn-load-tileset"),
    fileTileset: document.getElementById("file-tileset"),
    tilesetMeta: document.getElementById("tileset-meta"),
    selectionMeta: document.getElementById("selection-meta"),
    btnResetGroup: document.getElementById("btn-reset-group"),
    palettePanelWidth: document.getElementById("palette-panel-width"),
    palettePanelResizer: document.getElementById("palette-panel-resizer"),
    paletteCanvas: document.getElementById("palette-canvas"),
    mapCanvas: document.getElementById("map-canvas"),
    mapWidth: document.getElementById("map-width"),
    mapHeight: document.getElementById("map-height"),
    mapSizeForm: document.getElementById("map-size-form"),
    layerList: document.getElementById("layer-list"),
    btnAddLayer: document.getElementById("btn-add-layer"),
    btnLayerUp: document.getElementById("btn-layer-up"),
    btnLayerDown: document.getElementById("btn-layer-down"),
    btnRenameLayer: document.getElementById("btn-rename-layer"),
    btnDeleteLayer: document.getElementById("btn-delete-layer"),
  };

  const paletteCtx = els.paletteCanvas.getContext("2d");
  const mapCtx = els.mapCanvas.getContext("2d");

  const state = {
    width: DEFAULT_WIDTH,
    height: DEFAULT_HEIGHT,
    tileset: {
      imagePath: DEFAULT_TILESET_IMAGE,
      columns: 0,
      rows: 0,
      godotSourceId: 0,
      bitmap: null,
    },
    layers: [],
    activeLayerId: "floor",
    tool: "brush",
    selectedTile: null,
    groupTiles: [],
    palettePanelWidth: PANEL_DEFAULT_WIDTH,
    zoom: 3,
    panX: 24,
    panY: 24,
    showGrid: true,
    hoverCell: null,
    painting: false,
    panning: false,
    spaceDown: false,
    lastPan: null,
    strokeCells: new Set(),
    strokeBefore: null,
    undoStack: [],
    redoStack: [],
    layerSerial: 1,
  };

  function setStatus(text) {
    els.status.textContent = text;
  }

  function tileKey(tile) {
    return tile.atlasX + ":" + tile.atlasY;
  }

  function cloneTile(tile) {
    return tile ? { atlasX: tile.atlasX, atlasY: tile.atlasY } : null;
  }

  function makeEmptyGrid(width, height) {
    const cells = [];
    for (let y = 0; y < height; y += 1) {
      const row = [];
      for (let x = 0; x < width; x += 1) {
        row.push(null);
      }
      cells.push(row);
    }
    return cells;
  }

  function cloneGrid(grid) {
    return grid.map(function (row) {
      return row.map(cloneTile);
    });
  }

  function createLayer(id, name, order) {
    return {
      id: id,
      name: name,
      order: order,
      visible: true,
      locked: false,
      cells: makeEmptyGrid(state.width, state.height),
    };
  }

  function defaultLayers() {
    return [
      createLayer("void", "Void", 0),
      createLayer("floor", "Floor", 1),
      createLayer("walls", "Walls", 2),
    ];
  }

  function sortedLayers() {
    return state.layers.slice().sort(function (a, b) {
      return a.order - b.order;
    });
  }

  function activeLayer() {
    return state.layers.find(function (layer) {
      return layer.id === state.activeLayerId;
    }) || null;
  }

  function snapshot() {
    return {
      width: state.width,
      height: state.height,
      activeLayerId: state.activeLayerId,
      layers: state.layers.map(function (layer) {
        return {
          id: layer.id,
          name: layer.name,
          order: layer.order,
          visible: layer.visible,
          locked: layer.locked,
          cells: cloneGrid(layer.cells),
        };
      }),
    };
  }

  function restoreSnapshot(snap) {
    state.width = snap.width;
    state.height = snap.height;
    state.activeLayerId = snap.activeLayerId;
    state.layers = snap.layers.map(function (layer) {
      return {
        id: layer.id,
        name: layer.name,
        order: layer.order,
        visible: layer.visible,
        locked: layer.locked,
        cells: cloneGrid(layer.cells),
      };
    });
    els.mapWidth.value = String(state.width);
    els.mapHeight.value = String(state.height);
    renderLayers();
    drawMap();
    updateHistoryButtons();
  }

  function pushHistory(before) {
    state.undoStack.push(before);
    if (state.undoStack.length > 80) {
      state.undoStack.shift();
    }
    state.redoStack = [];
    updateHistoryButtons();
  }

  function updateHistoryButtons() {
    els.undo.disabled = state.undoStack.length === 0;
    els.redo.disabled = state.redoStack.length === 0;
  }

  function undo() {
    if (!state.undoStack.length) {
      return;
    }
    state.redoStack.push(snapshot());
    restoreSnapshot(state.undoStack.pop());
    setStatus("Отмена");
  }

  function redo() {
    if (!state.redoStack.length) {
      return;
    }
    state.undoStack.push(snapshot());
    restoreSnapshot(state.redoStack.pop());
    setStatus("Повтор");
  }

  function resizeGrid(grid, width, height) {
    const next = makeEmptyGrid(width, height);
    const copyH = Math.min(height, grid.length);
    const copyW = Math.min(width, grid[0] ? grid[0].length : 0);
    for (let y = 0; y < copyH; y += 1) {
      for (let x = 0; x < copyW; x += 1) {
        next[y][x] = cloneTile(grid[y][x]);
      }
    }
    return next;
  }

  function applyMapSize(width, height) {
    const nextW = clampInt(width, MIN_MAP, MAX_MAP);
    const nextH = clampInt(height, MIN_MAP, MAX_MAP);
    if (nextW === state.width && nextH === state.height) {
      return;
    }
    const before = snapshot();
    state.width = nextW;
    state.height = nextH;
    state.layers.forEach(function (layer) {
      layer.cells = resizeGrid(layer.cells, nextW, nextH);
    });
    pushHistory(before);
    els.mapWidth.value = String(state.width);
    els.mapHeight.value = String(state.height);
    drawMap();
    setStatus("Размер карты: " + state.width + "×" + state.height);
  }

  function clampInt(value, min, max) {
    const n = Number.parseInt(value, 10);
    if (!Number.isFinite(n)) {
      return min;
    }
    return Math.max(min, Math.min(max, n));
  }

  function resetMap() {
    state.width = DEFAULT_WIDTH;
    state.height = DEFAULT_HEIGHT;
    state.layers = defaultLayers();
    state.activeLayerId = "floor";
    state.undoStack = [];
    state.redoStack = [];
    state.layerSerial = 1;
    els.mapWidth.value = String(state.width);
    els.mapHeight.value = String(state.height);
    renderLayers();
    updateHistoryButtons();
    drawMap();
    setStatus("Новая карта 19×9");
  }

  function loadTilesetFromUrl(url, imagePath) {
    return new Promise(function (resolve, reject) {
      const img = new Image();
      img.onload = function () {
        resolve({ img: img, imagePath: imagePath || url });
      };
      img.onerror = function () {
        reject(new Error("Не удалось загрузить " + url));
      };
      img.src = url;
    });
  }

  function applyTilesetImage(img, imagePath) {
    const columns = Math.floor(img.width / TILE_SIZE);
    const rows = Math.floor(img.height / TILE_SIZE);
    if (columns < 1 || rows < 1) {
      throw new Error("Атлас меньше одного тайла 16×16");
    }
    state.tileset.bitmap = img;
    state.tileset.columns = columns;
    state.tileset.rows = rows;
    state.tileset.imagePath = imagePath || DEFAULT_TILESET_IMAGE;
    if (state.selectedTile && !tileInAtlas(state.selectedTile)) {
      state.selectedTile = { atlasX: 0, atlasY: 0 };
    }
    state.groupTiles = state.groupTiles.filter(tileInAtlas);
    if (!state.selectedTile) {
      state.selectedTile = { atlasX: 0, atlasY: 0 };
    }
    drawPalette();
    drawMap();
    updateTilesetMeta();
    setStatus("Тайлсет загружен: " + columns + "×" + rows);
  }

  function tileInAtlas(tile) {
    return (
      tile &&
      tile.atlasX >= 0 &&
      tile.atlasY >= 0 &&
      tile.atlasX < state.tileset.columns &&
      tile.atlasY < state.tileset.rows
    );
  }

  function tryLoadDefaultTileset() {
    let index = 0;
    function next() {
      if (index >= DEFAULT_TILESET_CANDIDATES.length) {
        setStatus("Загрузите PNG тайлсета");
        updateTilesetMeta();
        return;
      }
      const url = DEFAULT_TILESET_CANDIDATES[index];
      index += 1;
      loadTilesetFromUrl(url, DEFAULT_TILESET_IMAGE)
        .then(function (result) {
          applyTilesetImage(result.img, DEFAULT_TILESET_IMAGE);
        })
        .catch(next);
    }
    next();
  }

  function updateTilesetMeta() {
    if (!state.tileset.bitmap) {
      els.tilesetMeta.textContent = "Атлас не загружен";
    } else {
      els.tilesetMeta.textContent =
        state.tileset.columns +
        "×" +
        state.tileset.rows +
        " тайлов · " +
        state.tileset.imagePath;
    }
    updateSelectionMeta();
  }

  function updateSelectionMeta() {
    if (state.tool === "group") {
      if (!state.groupTiles.length) {
        els.selectionMeta.textContent = "Группа пуста: выберите N тайлов";
      } else {
        els.selectionMeta.textContent =
          "Группа: " +
          state.groupTiles.length +
          " тайлов (" +
          state.groupTiles.map(tileKey).join(", ") +
          ")";
      }
      els.btnResetGroup.disabled = state.groupTiles.length === 0;
      return;
    }
    els.btnResetGroup.disabled = state.groupTiles.length === 0;
    if (!state.selectedTile) {
      els.selectionMeta.textContent = "Выбран тайл: нет";
      return;
    }
    els.selectionMeta.textContent = "Выбран тайл: " + tileKey(state.selectedTile);
  }

  function resetGroup() {
    state.groupTiles = [];
    drawPalette();
    updateSelectionMeta();
    setStatus("Группа сброшена");
  }

  function clampPanelWidth(value) {
    return clampInt(value, PANEL_MIN_WIDTH, PANEL_MAX_WIDTH);
  }

  function applyPalettePanelWidth(value, persist) {
    const width = clampPanelWidth(value);
    state.palettePanelWidth = width;
    document.documentElement.style.setProperty("--palette-panel-width", width + "px");
    els.palettePanelWidth.value = String(width);
    if (persist) {
      try {
        window.localStorage.setItem(PANEL_WIDTH_KEY, String(width));
      } catch (error) {
        // localStorage может быть недоступен при открытии файла с диска
      }
    }
    resizeMapCanvas();
  }

  function loadPalettePanelWidth() {
    let stored = PANEL_DEFAULT_WIDTH;
    try {
      const raw = window.localStorage.getItem(PANEL_WIDTH_KEY);
      if (raw) {
        stored = raw;
      }
    } catch (error) {
      stored = PANEL_DEFAULT_WIDTH;
    }
    applyPalettePanelWidth(stored, false);
  }

  function drawPalette() {
    const canvas = els.paletteCanvas;
    const img = state.tileset.bitmap;
    if (!img) {
      canvas.width = 160;
      canvas.height = 160;
      paletteCtx.fillStyle = "#0f0c12";
      paletteCtx.fillRect(0, 0, canvas.width, canvas.height);
      return;
    }
    canvas.width = state.tileset.columns * TILE_SIZE * PALETTE_SCALE;
    canvas.height = state.tileset.rows * TILE_SIZE * PALETTE_SCALE;
    paletteCtx.imageSmoothingEnabled = false;
    paletteCtx.clearRect(0, 0, canvas.width, canvas.height);
    paletteCtx.drawImage(img, 0, 0, canvas.width, canvas.height);

    paletteCtx.strokeStyle = "rgba(255,255,255,0.18)";
    paletteCtx.lineWidth = 1;
    for (let x = 0; x <= state.tileset.columns; x += 1) {
      const px = x * TILE_SIZE * PALETTE_SCALE + 0.5;
      paletteCtx.beginPath();
      paletteCtx.moveTo(px, 0);
      paletteCtx.lineTo(px, canvas.height);
      paletteCtx.stroke();
    }
    for (let y = 0; y <= state.tileset.rows; y += 1) {
      const py = y * TILE_SIZE * PALETTE_SCALE + 0.5;
      paletteCtx.beginPath();
      paletteCtx.moveTo(0, py);
      paletteCtx.lineTo(canvas.width, py);
      paletteCtx.stroke();
    }

    const selected = state.tool === "group" ? state.groupTiles : state.selectedTile ? [state.selectedTile] : [];
    selected.forEach(function (tile) {
      paletteCtx.strokeStyle = "#d4a15a";
      paletteCtx.lineWidth = 2;
      paletteCtx.strokeRect(
        tile.atlasX * TILE_SIZE * PALETTE_SCALE + 1,
        tile.atlasY * TILE_SIZE * PALETTE_SCALE + 1,
        TILE_SIZE * PALETTE_SCALE - 2,
        TILE_SIZE * PALETTE_SCALE - 2
      );
    });
  }

  function resizeMapCanvas() {
    const wrap = els.mapCanvas.parentElement;
    const dpr = window.devicePixelRatio || 1;
    const width = Math.max(1, wrap.clientWidth);
    const height = Math.max(1, wrap.clientHeight);
    els.mapCanvas.width = Math.floor(width * dpr);
    els.mapCanvas.height = Math.floor(height * dpr);
    els.mapCanvas.style.width = width + "px";
    els.mapCanvas.style.height = height + "px";
    mapCtx.setTransform(dpr, 0, 0, dpr, 0, 0);
    drawMap();
  }

  function cellSize() {
    return TILE_SIZE * state.zoom;
  }

  function worldToScreen(x, y) {
    return {
      x: state.panX + x * cellSize(),
      y: state.panY + y * cellSize(),
    };
  }

  function screenToCell(clientX, clientY) {
    const rect = els.mapCanvas.getBoundingClientRect();
    const x = clientX - rect.left;
    const y = clientY - rect.top;
    const cellX = Math.floor((x - state.panX) / cellSize());
    const cellY = Math.floor((y - state.panY) / cellSize());
    return { x: cellX, y: cellY, inside: cellX >= 0 && cellY >= 0 && cellX < state.width && cellY < state.height };
  }

  function drawMap() {
    const cssWidth = els.mapCanvas.clientWidth;
    const cssHeight = els.mapCanvas.clientHeight;
    mapCtx.clearRect(0, 0, cssWidth, cssHeight);
    mapCtx.imageSmoothingEnabled = false;

    const size = cellSize();
    const origin = worldToScreen(0, 0);
    mapCtx.fillStyle = "#0c0a10";
    mapCtx.fillRect(origin.x, origin.y, state.width * size, state.height * size);

    const img = state.tileset.bitmap;
    sortedLayers().forEach(function (layer) {
      if (!layer.visible) {
        return;
      }
      for (let y = 0; y < state.height; y += 1) {
        for (let x = 0; x < state.width; x += 1) {
          const tile = layer.cells[y][x];
          if (!tile || !img) {
            continue;
          }
          mapCtx.drawImage(
            img,
            tile.atlasX * TILE_SIZE,
            tile.atlasY * TILE_SIZE,
            TILE_SIZE,
            TILE_SIZE,
            origin.x + x * size,
            origin.y + y * size,
            size,
            size
          );
        }
      }
    });

    if (state.showGrid) {
      mapCtx.strokeStyle = "rgba(255,255,255,0.12)";
      mapCtx.lineWidth = 1;
      for (let x = 0; x <= state.width; x += 1) {
        const px = origin.x + x * size + 0.5;
        mapCtx.beginPath();
        mapCtx.moveTo(px, origin.y);
        mapCtx.lineTo(px, origin.y + state.height * size);
        mapCtx.stroke();
      }
      for (let y = 0; y <= state.height; y += 1) {
        const py = origin.y + y * size + 0.5;
        mapCtx.beginPath();
        mapCtx.moveTo(origin.x, py);
        mapCtx.lineTo(origin.x + state.width * size, py);
        mapCtx.stroke();
      }
    }

    mapCtx.strokeStyle = "#d4a15a";
    mapCtx.lineWidth = 2;
    mapCtx.strokeRect(origin.x + 1, origin.y + 1, state.width * size - 2, state.height * size - 2);

    if (state.hoverCell && state.hoverCell.inside) {
      mapCtx.strokeStyle = "#7ec8a3";
      mapCtx.lineWidth = 2;
      mapCtx.strokeRect(
        origin.x + state.hoverCell.x * size + 1,
        origin.y + state.hoverCell.y * size + 1,
        size - 2,
        size - 2
      );
    }
  }

  function setZoom(next) {
    state.zoom = Math.max(MIN_ZOOM, Math.min(MAX_ZOOM, next));
    els.zoomLabel.textContent = state.zoom + "×";
    drawMap();
  }

  function pickBrushTile() {
    if (state.tool === "eraser") {
      return null;
    }
    if (state.tool === "group") {
      if (!state.groupTiles.length) {
        return undefined;
      }
      const index = Math.floor(Math.random() * state.groupTiles.length);
      return cloneTile(state.groupTiles[index]);
    }
    if (!state.selectedTile) {
      return undefined;
    }
    return cloneTile(state.selectedTile);
  }

  function paintCell(cell) {
    const layer = activeLayer();
    if (!layer || layer.locked || !cell.inside) {
      return;
    }
    const key = cell.x + "," + cell.y;
    if (state.strokeCells.has(key)) {
      return;
    }
    const nextTile = pickBrushTile();
    if (nextTile === undefined) {
      setStatus(state.tool === "group" ? "Сначала выберите тайлы группы" : "Сначала выберите тайл");
      return;
    }
    state.strokeCells.add(key);
    layer.cells[cell.y][cell.x] = nextTile;
    drawMap();
  }

  function beginStroke(cell) {
    const layer = activeLayer();
    if (!layer) {
      return;
    }
    if (layer.locked) {
      setStatus("Слой заблокирован");
      return;
    }
    state.painting = true;
    state.strokeCells = new Set();
    state.strokeBefore = snapshot();
    paintCell(cell);
  }

  function endStroke() {
    if (!state.painting) {
      return;
    }
    state.painting = false;
    if (state.strokeBefore && state.strokeCells.size > 0) {
      pushHistory(state.strokeBefore);
    }
    state.strokeBefore = null;
    state.strokeCells = new Set();
  }

  function setTool(tool) {
    state.tool = tool;
    els.toolBrush.classList.toggle("is-active", tool === "brush");
    els.toolGroup.classList.toggle("is-active", tool === "group");
    els.toolEraser.classList.toggle("is-active", tool === "eraser");
    drawPalette();
    updateSelectionMeta();
  }

  function onPaletteClick(event) {
    if (!state.tileset.bitmap) {
      return;
    }
    const rect = els.paletteCanvas.getBoundingClientRect();
    const scaleX = els.paletteCanvas.width / rect.width;
    const scaleY = els.paletteCanvas.height / rect.height;
    const px = (event.clientX - rect.left) * scaleX;
    const py = (event.clientY - rect.top) * scaleY;
    const atlasX = Math.floor(px / (TILE_SIZE * PALETTE_SCALE));
    const atlasY = Math.floor(py / (TILE_SIZE * PALETTE_SCALE));
    const tile = { atlasX: atlasX, atlasY: atlasY };
    if (!tileInAtlas(tile)) {
      return;
    }
    if (state.tool === "group") {
      const key = tileKey(tile);
      const index = state.groupTiles.findIndex(function (item) {
        return tileKey(item) === key;
      });
      if (index >= 0) {
        state.groupTiles.splice(index, 1);
      } else {
        state.groupTiles.push(tile);
      }
    } else {
      state.selectedTile = tile;
      if (state.tool === "eraser") {
        setTool("brush");
      }
    }
    drawPalette();
    updateSelectionMeta();
  }

  function renderLayers() {
    const layers = sortedLayers().slice().reverse();
    els.layerList.innerHTML = "";
    layers.forEach(function (layer) {
      const item = document.createElement("li");
      item.className = "layer-item" + (layer.id === state.activeLayerId ? " is-active" : "");
      item.dataset.layerId = layer.id;

      const visible = document.createElement("input");
      visible.type = "checkbox";
      visible.checked = layer.visible;
      visible.title = "Видимость";
      visible.addEventListener("click", function (event) {
        event.stopPropagation();
      });
      visible.addEventListener("change", function () {
        layer.visible = visible.checked;
        drawMap();
      });

      const name = document.createElement("span");
      name.textContent = layer.name;

      const locked = document.createElement("input");
      locked.type = "checkbox";
      locked.checked = layer.locked;
      locked.title = "Блокировка";
      locked.addEventListener("click", function (event) {
        event.stopPropagation();
      });
      locked.addEventListener("change", function () {
        layer.locked = locked.checked;
      });

      const order = document.createElement("span");
      order.textContent = String(layer.order);
      order.title = "Порядок";

      item.appendChild(visible);
      item.appendChild(name);
      item.appendChild(locked);
      item.appendChild(order);
      item.addEventListener("click", function () {
        state.activeLayerId = layer.id;
        renderLayers();
      });
      els.layerList.appendChild(item);
    });
  }

  function addLayer() {
    const before = snapshot();
    state.layerSerial += 1;
    const id = "layer_" + state.layerSerial;
    const order = state.layers.reduce(function (max, layer) {
      return Math.max(max, layer.order);
    }, -1) + 1;
    const layer = createLayer(id, "Слой " + state.layerSerial, order);
    state.layers.push(layer);
    state.activeLayerId = id;
    pushHistory(before);
    renderLayers();
    drawMap();
  }

  function moveActiveLayer(delta) {
    const layers = sortedLayers();
    const index = layers.findIndex(function (layer) {
      return layer.id === state.activeLayerId;
    });
    const swapIndex = index + delta;
    if (index < 0 || swapIndex < 0 || swapIndex >= layers.length) {
      return;
    }
    const before = snapshot();
    const current = layers[index];
    const other = layers[swapIndex];
    const tmp = current.order;
    current.order = other.order;
    other.order = tmp;
    pushHistory(before);
    renderLayers();
    drawMap();
  }

  function renameActiveLayer() {
    const layer = activeLayer();
    if (!layer) {
      return;
    }
    const next = window.prompt("Имя слоя", layer.name);
    if (next == null) {
      return;
    }
    const name = next.trim();
    if (!name || name === layer.name) {
      return;
    }
    const before = snapshot();
    layer.name = name;
    pushHistory(before);
    renderLayers();
  }

  function deleteActiveLayer() {
    if (state.layers.length <= 1) {
      setStatus("Нужен хотя бы один слой");
      return;
    }
    const before = snapshot();
    state.layers = state.layers.filter(function (layer) {
      return layer.id !== state.activeLayerId;
    });
    sortedLayers().forEach(function (layer, index) {
      layer.order = index;
    });
    const remaining = sortedLayers();
    state.activeLayerId = remaining[remaining.length - 1].id;
    pushHistory(before);
    renderLayers();
    drawMap();
  }

  function cellToJson(x, y, tile) {
    if (!tile) {
      return {
        x: x,
        y: y,
        empty: true,
        atlasX: null,
        atlasY: null,
        tileId: null,
        sourcePx: null,
      };
    }
    return {
      x: x,
      y: y,
      empty: false,
      atlasX: tile.atlasX,
      atlasY: tile.atlasY,
      tileId: tileKey(tile),
      sourcePx: {
        x: tile.atlasX * TILE_SIZE,
        y: tile.atlasY * TILE_SIZE,
        w: TILE_SIZE,
        h: TILE_SIZE,
      },
    };
  }

  function exportMap() {
    const layers = sortedLayers().map(function (layer) {
      const cells = [];
      for (let y = 0; y < state.height; y += 1) {
        for (let x = 0; x < state.width; x += 1) {
          cells.push(cellToJson(x, y, layer.cells[y][x]));
        }
      }
      return {
        id: layer.id,
        name: layer.name,
        order: layer.order,
        visible: layer.visible,
        locked: layer.locked,
        cells: cells,
      };
    });
    return {
      format: FORMAT,
      version: VERSION,
      tileSize: TILE_SIZE,
      width: state.width,
      height: state.height,
      tileset: {
        image: state.tileset.imagePath,
        columns: state.tileset.columns,
        rows: state.tileset.rows,
        godotSourceId: state.tileset.godotSourceId,
      },
      layers: layers,
    };
  }

  function downloadJson() {
    const data = exportMap();
    const blob = new Blob([JSON.stringify(data, null, 2)], { type: "application/json" });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = "map-" + state.width + "x" + state.height + ".json";
    document.body.appendChild(link);
    link.click();
    link.remove();
    URL.revokeObjectURL(url);
    setStatus("JSON сохранён");
  }

  function importMap(data) {
    if (!data || data.format !== FORMAT) {
      throw new Error("Неизвестный формат карты");
    }
    const width = clampInt(data.width, MIN_MAP, MAX_MAP);
    const height = clampInt(data.height, MIN_MAP, MAX_MAP);
    if (!Array.isArray(data.layers) || !data.layers.length) {
      throw new Error("В JSON нет слоёв");
    }
    state.width = width;
    state.height = height;
    state.layers = data.layers.map(function (layer, index) {
      const next = createLayer(layer.id || "layer_" + index, layer.name || "Слой " + (index + 1), Number(layer.order) || index);
      next.visible = layer.visible !== false;
      next.locked = Boolean(layer.locked);
      if (Array.isArray(layer.cells)) {
        layer.cells.forEach(function (cell) {
          const x = Number(cell.x);
          const y = Number(cell.y);
          if (x < 0 || y < 0 || x >= width || y >= height) {
            return;
          }
          if (cell.empty || cell.atlasX == null || cell.atlasY == null) {
            next.cells[y][x] = null;
          } else {
            next.cells[y][x] = {
              atlasX: Number(cell.atlasX),
              atlasY: Number(cell.atlasY),
            };
          }
        });
      }
      return next;
    });
    const ordered = sortedLayers();
    ordered.forEach(function (layer, index) {
      layer.order = index;
    });
    state.activeLayerId = ordered[ordered.length - 1].id;
    if (data.tileset && data.tileset.image) {
      state.tileset.imagePath = data.tileset.image;
    }
    if (data.tileset && Number.isFinite(data.tileset.godotSourceId)) {
      state.tileset.godotSourceId = data.tileset.godotSourceId;
    }
    state.undoStack = [];
    state.redoStack = [];
    els.mapWidth.value = String(state.width);
    els.mapHeight.value = String(state.height);
    renderLayers();
    updateHistoryButtons();
    updateTilesetMeta();
    drawMap();
    setStatus("Карта загружена из JSON");
  }

  function readJsonFile(file) {
    const reader = new FileReader();
    reader.onload = function () {
      try {
        importMap(JSON.parse(String(reader.result)));
      } catch (error) {
        setStatus(error.message || "Не удалось прочитать JSON");
      }
    };
    reader.readAsText(file);
  }

  function bindEvents() {
    document.querySelectorAll("[data-tool]").forEach(function (button) {
      button.addEventListener("click", function () {
        setTool(button.dataset.tool);
      });
    });

    els.undo.addEventListener("click", undo);
    els.redo.addEventListener("click", redo);
    els.btnNew.addEventListener("click", function () {
      if (window.confirm("Создать новую карту? Несохранённые правки пропадут.")) {
        resetMap();
      }
    });
    els.btnSave.addEventListener("click", downloadJson);
    els.btnOpen.addEventListener("click", function () {
      els.fileJson.value = "";
      els.fileJson.click();
    });
    els.fileJson.addEventListener("change", function () {
      if (els.fileJson.files && els.fileJson.files[0]) {
        readJsonFile(els.fileJson.files[0]);
      }
    });
    els.btnResetGroup.addEventListener("click", resetGroup);
    els.palettePanelWidth.addEventListener("change", function () {
      applyPalettePanelWidth(els.palettePanelWidth.value, true);
    });
    els.palettePanelWidth.addEventListener("input", function () {
      applyPalettePanelWidth(els.palettePanelWidth.value, true);
    });
    els.palettePanelResizer.addEventListener("pointerdown", function (event) {
      event.preventDefault();
      els.palettePanelResizer.classList.add("is-dragging");
      function onMove(moveEvent) {
        applyPalettePanelWidth(moveEvent.clientX, false);
      }
      function onUp() {
        els.palettePanelResizer.classList.remove("is-dragging");
        window.removeEventListener("pointermove", onMove);
        window.removeEventListener("pointerup", onUp);
        window.removeEventListener("pointercancel", onUp);
        applyPalettePanelWidth(state.palettePanelWidth, true);
      }
      window.addEventListener("pointermove", onMove);
      window.addEventListener("pointerup", onUp);
      window.addEventListener("pointercancel", onUp);
    });
    els.btnLoadTileset.addEventListener("click", function () {
      els.fileTileset.value = "";
      els.fileTileset.click();
    });
    els.fileTileset.addEventListener("change", function () {
      const file = els.fileTileset.files && els.fileTileset.files[0];
      if (!file) {
        return;
      }
      const url = URL.createObjectURL(file);
      loadTilesetFromUrl(url, file.name)
        .then(function (result) {
          applyTilesetImage(result.img, file.name);
        })
        .catch(function (error) {
          setStatus(error.message);
        });
    });

    els.zoomIn.addEventListener("click", function () {
      setZoom(state.zoom + 1);
    });
    els.zoomOut.addEventListener("click", function () {
      setZoom(state.zoom - 1);
    });
    els.chkGrid.addEventListener("change", function () {
      state.showGrid = els.chkGrid.checked;
      drawMap();
    });

    els.paletteCanvas.addEventListener("click", onPaletteClick);

    els.mapSizeForm.addEventListener("submit", function (event) {
      event.preventDefault();
      applyMapSize(els.mapWidth.value, els.mapHeight.value);
    });

    els.btnAddLayer.addEventListener("click", addLayer);
    els.btnLayerUp.addEventListener("click", function () {
      moveActiveLayer(1);
    });
    els.btnLayerDown.addEventListener("click", function () {
      moveActiveLayer(-1);
    });
    els.btnRenameLayer.addEventListener("click", renameActiveLayer);
    els.btnDeleteLayer.addEventListener("click", deleteActiveLayer);

    els.mapCanvas.addEventListener("pointerdown", function (event) {
      els.mapCanvas.setPointerCapture(event.pointerId);
      const panGesture = event.button === 1 || (event.button === 0 && state.spaceDown);
      if (panGesture) {
        state.panning = true;
        state.lastPan = { x: event.clientX, y: event.clientY };
        els.mapCanvas.style.cursor = "grabbing";
        return;
      }
      if (event.button !== 0) {
        return;
      }
      beginStroke(screenToCell(event.clientX, event.clientY));
    });

    els.mapCanvas.addEventListener("pointermove", function (event) {
      state.hoverCell = screenToCell(event.clientX, event.clientY);
      if (state.panning && state.lastPan) {
        state.panX += event.clientX - state.lastPan.x;
        state.panY += event.clientY - state.lastPan.y;
        state.lastPan = { x: event.clientX, y: event.clientY };
        drawMap();
        return;
      }
      if (state.painting) {
        paintCell(state.hoverCell);
        return;
      }
      drawMap();
    });

    function stopPointer() {
      endStroke();
      state.panning = false;
      state.lastPan = null;
      els.mapCanvas.style.cursor = state.spaceDown ? "grab" : "crosshair";
    }

    els.mapCanvas.addEventListener("pointerup", stopPointer);
    els.mapCanvas.addEventListener("pointercancel", stopPointer);
    els.mapCanvas.addEventListener("pointerleave", function () {
      state.hoverCell = null;
      if (!state.painting && !state.panning) {
        drawMap();
      }
    });

    els.mapCanvas.addEventListener("wheel", function (event) {
      event.preventDefault();
      setZoom(state.zoom + (event.deltaY < 0 ? 1 : -1));
    }, { passive: false });

    window.addEventListener("keydown", function (event) {
      if (event.code === "Space") {
        state.spaceDown = true;
        els.mapCanvas.style.cursor = "grab";
        event.preventDefault();
      }
      if (event.target && (event.target.tagName === "INPUT" || event.target.tagName === "TEXTAREA")) {
        return;
      }
      if (event.key === "b" || event.key === "B") {
        setTool("brush");
      } else if (event.key === "g" || event.key === "G") {
        setTool("group");
      } else if (event.key === "e" || event.key === "E") {
        setTool("eraser");
      } else if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === "z") {
        event.preventDefault();
        if (event.shiftKey) {
          redo();
        } else {
          undo();
        }
      } else if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === "y") {
        event.preventDefault();
        redo();
      }
    });

    window.addEventListener("keyup", function (event) {
      if (event.code === "Space") {
        state.spaceDown = false;
        els.mapCanvas.style.cursor = "crosshair";
      }
    });

    window.addEventListener("resize", resizeMapCanvas);
  }

  function init() {
    state.layers = defaultLayers();
    bindEvents();
    loadPalettePanelWidth();
    renderLayers();
    updateHistoryButtons();
    resizeMapCanvas();
    tryLoadDefaultTileset();
    setTool("brush");
  }

  window.IdleSummonerMapEditor = {
    exportMap: exportMap,
    importMap: importMap,
    getState: function () {
      return {
        width: state.width,
        height: state.height,
        tool: state.tool,
        activeLayerId: state.activeLayerId,
        selectedTile: cloneTile(state.selectedTile),
        groupTiles: state.groupTiles.map(cloneTile),
        tilesetLoaded: Boolean(state.tileset.bitmap),
        layers: state.layers.map(function (layer) {
          return {
            id: layer.id,
            name: layer.name,
            order: layer.order,
            visible: layer.visible,
            locked: layer.locked,
          };
        }),
      };
    },
    paintAt: function (x, y) {
      beginStroke({ x: x, y: y, inside: x >= 0 && y >= 0 && x < state.width && y < state.height });
      endStroke();
    },
    setTool: setTool,
    setActiveLayer: function (id) {
      state.activeLayerId = id;
      renderLayers();
    },
    selectTile: function (atlasX, atlasY) {
      state.selectedTile = { atlasX: atlasX, atlasY: atlasY };
      drawPalette();
      updateSelectionMeta();
    },
    setGroupTiles: function (tiles) {
      state.groupTiles = tiles.map(function (tile) {
        return { atlasX: tile.atlasX, atlasY: tile.atlasY };
      });
      drawPalette();
      updateSelectionMeta();
    },
    resetGroup: resetGroup,
    setPalettePanelWidth: function (width) {
      applyPalettePanelWidth(width, true);
    },
  };

  init();
})();
