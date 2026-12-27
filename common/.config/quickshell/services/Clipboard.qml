pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Clipboard history backed by cliphist.
// Lists entries via `cliphist list`, decodes binary image entries to a cache folder so Image
// elements can display thumbnails and full-size previews, and supports copy / delete / wipe.
Singleton {
    id: root

    readonly property string cacheDir: (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache")) + "/cliphist-preview"

    property bool active: false
    property bool loading: false
    property var entries: []          // [{ id, text, raw, isImage, ext, size, dims }]
    property var decodedMap: ({})     // id -> file:// URL once decoded
    property int previewVersion: 0    // bumped when a preview finishes decoding
    property string error: ""

    // Queue of image entries waiting to be decoded to cacheDir
    property var decodeQueue: []
    property string decodingId: ""
    property string decodingPath: ""

    // Full text preview for the currently selected text entry (cliphist list truncates long lines)
    property string selectedTextId: ""
    property string selectedTextFull: ""
    property bool loadingFullText: false

    readonly property var imageRe: /^\[\[\s*binary data\s+(.+?)\s+(png|jpe?g|webp|gif|bmp|tiff?)\s*(\d+x\d+)?\s*\]\]$/i

    onActiveChanged: {
        if (active) {
            refresh();
        } else {
            selectedTextId = "";
            selectedTextFull = "";
        }
    }

    function refresh() {
        if (listProc.running)
            return;
        error = "";
        loading = true;
        listProc.running = true;
    }

    function parseEntries(output) {
        const lines = output.split(/\r?\n/);
        const out = [];
        for (let i = 0; i < lines.length; i++) {
            const line = lines[i];
            if (!line)
                continue;
            const tab = line.indexOf("\t");
            if (tab < 0)
                continue;
            const id = line.slice(0, tab);
            const text = line.slice(tab + 1);
            const m = text.match(imageRe);
            if (m) {
                const ext = m[2].toLowerCase() === "jpeg" ? "jpg" : m[2].toLowerCase();
                out.push({
                    id: id,
                    text: text,
                    raw: line,
                    isImage: true,
                    ext: ext,
                    size: m[1],
                    dims: m[3] || ""
                });
            } else {
                out.push({
                    id: id,
                    text: text,
                    raw: line,
                    isImage: false,
                    ext: "",
                    size: "",
                    dims: ""
                });
            }
        }
        return out;
    }

    function previewUrl(entry) {
        // Touch previewVersion so QML re-evaluates bindings when a decode completes
        const _v = previewVersion;
        if (!entry || !entry.isImage)
            return "";
        return decodedMap[entry.id] || "";
    }

    function enqueuePreviews(list) {
        const q = [];
        const keep = {};
        for (let i = 0; i < list.length; i++) {
            const e = list[i];
            if (!e.isImage)
                continue;
            if (decodedMap[e.id]) {
                keep[e.id] = decodedMap[e.id];
            } else {
                q.push({ id: e.id, ext: e.ext });
            }
        }
        decodedMap = keep;
        decodeQueue = q;
        processNextDecode();
    }

    function processNextDecode() {
        if (decodeProc.running || decodeQueue.length === 0)
            return;
        const item = decodeQueue[0];
        decodeQueue = decodeQueue.slice(1);
        decodingId = item.id;
        decodingPath = cacheDir + "/" + item.id + "." + item.ext;
        decodeProc.command = [
            "sh", "-c",
            "mkdir -p \"$1\" && { [ -s \"$2\" ] || cliphist decode \"$3\" > \"$2\"; }",
            "_", cacheDir, decodingPath, item.id
        ];
        decodeProc.running = true;
    }

    function loadFullText(entry) {
        if (!entry || entry.isImage) {
            selectedTextId = "";
            selectedTextFull = "";
            loadingFullText = false;
            return;
        }
        if (selectedTextId === entry.id)
            return;
        selectedTextId = entry.id;
        selectedTextFull = entry.text;
        loadingFullText = true;
        if (fullTextProc.running)
            fullTextProc.running = false;
        fullTextProc.targetId = entry.id;
        fullTextProc.command = ["cliphist", "decode", entry.id];
        fullTextProc.running = true;
    }

    function copy(id) {
        if (!id)
            return;
        copyProc.command = ["sh", "-c", "cliphist decode \"$1\" | wl-copy", "_", String(id)];
        copyProc.running = true;
    }

    function remove(id) {
        if (!id)
            return;
        removeProc.targetId = String(id);
        removeProc.command = [
            "sh", "-c",
            "cliphist list | awk -F'\t' -v id=\"$1\" '$1 == id { print; exit }' | cliphist delete && rm -f \"$2/$1\".*",
            "_", String(id), cacheDir
        ];
        removeProc.running = true;
    }

    function clearAll() {
        wipeProc.command = ["sh", "-c", "cliphist wipe && rm -rf \"$1\"", "_", cacheDir];
        wipeProc.running = true;
    }

    Process {
        id: listProc
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parsed = root.parseEntries(text);
                root.entries = parsed;
                root.loading = false;
                root.enqueuePreviews(parsed);
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                if (text && text.trim().length > 0)
                    root.error = text.trim();
            }
        }
        onExited: code => {
            root.loading = false;
            if (code !== 0 && !root.error)
                root.error = "cliphist exited with code " + code;
        }
    }

    Process {
        id: decodeProc
        onExited: code => {
            if (code === 0 && root.decodingId && root.decodingPath) {
                const next = Object.assign({}, root.decodedMap);
                next[root.decodingId] = "file://" + root.decodingPath;
                root.decodedMap = next;
                root.previewVersion += 1;
            }
            root.decodingId = "";
            root.decodingPath = "";
            root.processNextDecode();
        }
    }

    Process {
        id: fullTextProc
        property string targetId: ""
        stdout: StdioCollector {
            onStreamFinished: {
                if (fullTextProc.targetId === root.selectedTextId)
                    root.selectedTextFull = text;
            }
        }
        onExited: {
            if (fullTextProc.targetId === root.selectedTextId)
                root.loadingFullText = false;
        }
    }

    Process {
        id: copyProc
    }

    Process {
        id: removeProc
        property string targetId: ""
        onExited: code => {
            if (code === 0 && targetId) {
                const next = Object.assign({}, root.decodedMap);
                delete next[targetId];
                root.decodedMap = next;
                root.previewVersion += 1;
            }
            root.refresh();
        }
    }

    Process {
        id: wipeProc
        onExited: {
            root.entries = [];
            root.decodedMap = ({});
            root.decodeQueue = [];
            root.selectedTextId = "";
            root.selectedTextFull = "";
            root.previewVersion += 1;
        }
    }
}
