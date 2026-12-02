// Analyse d'image pour MIAGED :
//  1) réduit l'image (400 px max) et la compresse en JPEG pour Firestore
//  2) prédit la catégorie avec le modèle MobileNetV2 entraîné (TensorFlow.js)
// Le modèle est chargé depuis web/model/model.json et web/model/labels.json.

let miagedModel = null;
let miagedLabels = null;

function miagedLoadImage(dataUrl) {
  return new Promise((resolve, reject) => {
    const img = new Image();
    img.onload = () => resolve(img);
    img.onerror = () => reject(new Error('Image illisible'));
    img.src = dataUrl;
  });
}

async function miagedLoadModel() {
  if (miagedModel && miagedLabels) return;
  miagedModel = await tf.loadLayersModel('model/model.json');
  const response = await fetch('model/labels.json');
  miagedLabels = await response.json();
}

// Réduit l'image et la compresse jusqu'à rester sous ~700 Ko (limite Firestore : 1 Mo).
function miagedCompress(img) {
  let maxSide = 400;
  let quality = 0.75;
  let out = '';
  for (let i = 0; i < 6; i++) {
    const scale = Math.min(1, maxSide / Math.max(img.width, img.height));
    const w = Math.max(1, Math.round(img.width * scale));
    const h = Math.max(1, Math.round(img.height * scale));
    const canvas = document.createElement('canvas');
    canvas.width = w;
    canvas.height = h;
    const ctx = canvas.getContext('2d');
    ctx.fillStyle = '#ffffff'; // fond blanc (PNG transparents)
    ctx.fillRect(0, 0, w, h);
    ctx.drawImage(img, 0, 0, w, h);
    out = canvas.toDataURL('image/jpeg', quality);
    if (out.length < 700000) break;
    quality = Math.max(0.4, quality - 0.1);
    maxSide = Math.round(maxSide * 0.8);
  }
  return out;
}

// Appelée depuis Dart. Retourne une chaîne JSON : {image, category, confidence, error}
async function miagedPrepare(dataUrl) {
  const result = { image: '', category: '', confidence: 0, error: null };
  const img = await miagedLoadImage(dataUrl);
  result.image = miagedCompress(img);

  try {
    await miagedLoadModel();
    const probs = tf.tidy(() => {
      const input = tf.browser
        .fromPixels(img)
        .resizeBilinear([224, 224])
        .toFloat()
        .div(127.5)
        .sub(1) // même prétraitement que MobileNetV2 à l'entraînement : [-1, 1]
        .expandDims(0);
      return miagedModel.predict(input);
    });
    const values = await probs.data();
    probs.dispose();

    let best = 0;
    for (let i = 1; i < values.length; i++) {
      if (values[i] > values[best]) best = i;
    }
    result.category = miagedLabels[best];
    result.confidence = values[best];
  } catch (e) {
    console.error('[IA] Erreur de prédiction :', e);
    result.error = 'Modèle IA introuvable ou erreur de prédiction.';
  }
  return JSON.stringify(result);
}

window.miagedPrepare = miagedPrepare;
