// =====================================================
// PRODUCTLENS.AI - APP.JS
// Frontend : Dashboard, Upload, Workspace, Chatbot,
//            History, Guide, Logout, Camera
// Backend  : Python FastAPI + YOLO26s + Ollama Qwen3 + PostgreSQL
// =====================================================


// =====================================================
// 1. MENGAMBIL ELEMENT HTML
// =====================================================

const chooseButton = document.getElementById("chooseButton");
const fileInput = document.getElementById("fileInput");
const previewArea = document.getElementById("previewArea");
const imagePreview = document.getElementById("imagePreview");
const fileName = document.getElementById("fileName");
const changeButton = document.getElementById("changeButton");
const analyzeButton = document.getElementById("analyzeButton");
const statusMessage = document.getElementById("statusMessage");

const dashboardLink = document.getElementById("dashboardLink");
const analysisLink = document.getElementById("analysisLink");
const historyLink = document.getElementById("historyLink");
const guideLink = document.getElementById("guideLink");
const logoutButton = document.getElementById("logoutButton");

const dashboardPage = document.getElementById("dashboardPage");
const analysisPage = document.getElementById("analysisPage");
const workspace = document.getElementById("workspace");
const historyPage = document.getElementById("historyPage");
const guidePage = document.getElementById("guidePage");
const breadcrumb = document.getElementById("breadcrumb");

const totalAnalysisStat = document.getElementById("totalAnalysisStat");
const recentActivity = document.getElementById("recentActivity");

const backButton = document.getElementById("backButton");
const workspaceImage = document.getElementById("workspaceImage");
const workspaceFileName = document.getElementById("workspaceFileName");

const workspaceProductName = document.getElementById("workspaceProductName");
const workspaceProductBrand = document.getElementById("workspaceProductBrand");
const workspaceProductCategory = document.getElementById("workspaceProductCategory");
const workspaceProductDescription = document.getElementById("workspaceProductDescription");
const workspaceProductPackaging = document.getElementById("workspaceProductPackaging");
const workspaceProductConclusion = document.getElementById("workspaceProductConclusion");
const analysisStatus = document.getElementById("analysisStatus");

const chatInput = document.getElementById("chatInput");
const sendButton = document.getElementById("sendButton");
const chatMessages = document.getElementById("chatMessages");

const historyList = document.getElementById("historyList");
const totalHistory = document.getElementById("totalHistory");
const lastAnalysis = document.getElementById("lastAnalysis");

const clearHistoryButton = document.getElementById("clearHistoryButton");


// =====================================================
// 2. PENGATURAN DAN VARIABEL UTAMA
// =====================================================

const API_BASE_URL = "http://127.0.0.1:8000";

const CHAT_SESSION_KEY = "productlens_chat_session";
const CHAT_PRODUCT_SESSION_KEY = "productlens_product_sessions";

const MAX_FILE_SIZE = 10 * 1024 * 1024;

const ALLOWED_TYPES = [
    "image/jpeg",
    "image/png",
    "image/webp"
];

let currentImageUrl = null;
let currentFile = null;
let currentUploadedFile = null;

let isTyping = false;
let isUploading = false;

let currentProductId = null;
let currentProductData = null;

let chatHistoryLoadedForSession = null;
let currentSessionId = null;

let workspaceReturnPage = "analysis";

let askedQuestions = [];
let askedQuestionIntents = new Set();
let currentSuggestedQuestions = [];

// Menyimpan intent dari tombol rekomendasi yang diklik.
// Intent ini akan dicatat hanya jika backend berhasil menjawab.
let selectedSuggestionIntent = null;


// =====================================================
// 3. PEMERIKSAAN ELEMENT HTML
// =====================================================

const requiredElements = {
    chooseButton,
    fileInput,
    previewArea,
    imagePreview,
    fileName,
    changeButton,
    analyzeButton,
    statusMessage,

    dashboardLink,
    analysisLink,
    historyLink,
    guideLink,
    logoutButton,

    dashboardPage,
    analysisPage,
    workspace,
    historyPage,
    guidePage,
    breadcrumb,

    totalAnalysisStat,
    recentActivity,

    backButton,
    workspaceImage,
    workspaceFileName,

    workspaceProductName,
    workspaceProductBrand,
    workspaceProductCategory,
    workspaceProductDescription,
    workspaceProductPackaging,
    workspaceProductConclusion,
    analysisStatus,

    chatInput,
    sendButton,
    chatMessages,

    historyList,
    totalHistory,
    lastAnalysis,
    clearHistoryButton
};

Object.entries(requiredElements).forEach(function ([name, element]) {

    if (!element) {
        console.error(
            `ProductLens.AI: Elemen HTML "${name}" tidak ditemukan.`
        );
    }

});


// =====================================================
// 4. MEMBUAT DAN MENGELOLA IDENTITAS SESI CHAT
// =====================================================

function createNewSessionId() {

    return (
        window.crypto &&
        typeof window.crypto.randomUUID === "function"
    )
        ? window.crypto.randomUUID()
        : `productlens-${Date.now()}-${Math.random().toString(16).slice(2)}`;

}


function getCurrentSessionId() {

    if (currentSessionId) {
        return currentSessionId;
    }

    try {

        currentSessionId = localStorage.getItem(
            CHAT_SESSION_KEY
        );

        if (!currentSessionId) {

            currentSessionId = createNewSessionId();

            localStorage.setItem(
                CHAT_SESSION_KEY,
                currentSessionId
            );

        }

    } catch (error) {

        console.warn(
            "Session chat tidak dapat disimpan:",
            error
        );

        currentSessionId = createNewSessionId();

    }

    return currentSessionId;

}


function getProductSessionMap() {

    try {

        const savedMap = localStorage.getItem(
            CHAT_PRODUCT_SESSION_KEY
        );

        if (!savedMap) {
            return {};
        }

        const parsed = JSON.parse(savedMap);

        if (
            parsed &&
            typeof parsed === "object" &&
            !Array.isArray(parsed)
        ) {
            return parsed;
        }

    } catch (error) {

        console.warn(
            "Pemetaan sesi chat tidak dapat dibaca:",
            error
        );

    }

    return {};

}


function saveChatSessionForProduct(productId) {

    if (
        productId === null ||
        productId === undefined ||
        productId === ""
    ) {
        return;
    }

    try {

        const sessionMap = getProductSessionMap();

        sessionMap[String(productId)] =
            getCurrentSessionId();

        localStorage.setItem(
            CHAT_PRODUCT_SESSION_KEY,
            JSON.stringify(sessionMap)
        );

    } catch (error) {

        console.warn(
            "Sesi produk tidak dapat disimpan:",
            error
        );

    }

}


function useChatSessionForProduct(productId) {

    if (
        productId === null ||
        productId === undefined ||
        productId === ""
    ) {
        return startNewChatSession();
    }

    const sessionMap = getProductSessionMap();
    const productKey = String(productId);

    let savedSessionId = sessionMap[productKey];

    if (!savedSessionId) {

        savedSessionId = createNewSessionId();
        sessionMap[productKey] = savedSessionId;

        try {

            localStorage.setItem(
                CHAT_PRODUCT_SESSION_KEY,
                JSON.stringify(sessionMap)
            );

        } catch (error) {

            console.warn(
                "Sesi produk tidak dapat disimpan:",
                error
            );

        }

    }

    currentSessionId = savedSessionId;

    try {

        localStorage.setItem(
            CHAT_SESSION_KEY,
            savedSessionId
        );

    } catch (error) {

        console.warn(
            "Sesi aktif tidak dapat disimpan:",
            error
        );

    }

    chatHistoryLoadedForSession = null;

    console.log(
        "[ProductLens.AI] Menggunakan sesi produk:",
        productId,
        savedSessionId
    );

    return savedSessionId;

}


function startNewChatSession() {

    currentSessionId = createNewSessionId();

    try {

        localStorage.setItem(
            CHAT_SESSION_KEY,
            currentSessionId
        );

    } catch (error) {

        console.warn(
            "Sesi baru tidak dapat disimpan:",
            error
        );

    }

    chatHistoryLoadedForSession = currentSessionId;

    currentProductId = null;
    currentProductData = null;

    askedQuestions = [];
    askedQuestionIntents = new Set();
    currentSuggestedQuestions = [];
    selectedSuggestionIntent = null;

    if (chatMessages) {
        chatMessages.innerHTML = "";
    }

    console.log(
        "[ProductLens.AI] Sesi chat baru dibuat:",
        currentSessionId
    );

    return currentSessionId;

}


// =====================================================
// 5. NAVIGASI LIMA HALAMAN
// =====================================================

function showPage(page) {

    const pages = {
        dashboard: dashboardPage,
        analysis: analysisPage,
        workspace: workspace,
        history: historyPage,
        guide: guidePage
    };

    const selectedPage = pages[page];

    if (!selectedPage) {

        console.error(
            `ProductLens.AI: Halaman "${page}" tidak ditemukan.`
        );

        return false;

    }

    Object.entries(pages).forEach(function ([pageName, element]) {

        if (!element) return;

        const isActive = pageName === page;

        element.hidden = !isActive;

        element.setAttribute(
            "aria-hidden",
            String(!isActive)
        );

    });

    dashboardLink?.classList.toggle(
        "active",
        page === "dashboard"
    );

    analysisLink?.classList.toggle(
        "active",
        page === "analysis" || page === "workspace"
    );

    historyLink?.classList.toggle(
        "active",
        page === "history"
    );

    guideLink?.classList.toggle(
        "active",
        page === "guide"
    );

    const pageNames = {
        dashboard: "ProductLens.AI / Dashboard",
        analysis: "ProductLens.AI / Analisis Produk",
        workspace: "ProductLens.AI / AI Workspace",
        history: "ProductLens.AI / Riwayat Analisis",
        guide: "ProductLens.AI / Panduan"
    };

    if (breadcrumb) {
        breadcrumb.textContent =
            pageNames[page] || "ProductLens.AI";
    }

    window.scrollTo({
        top: 0,
        behavior: "smooth"
    });

    console.log(
        `ProductLens.AI: Halaman ${page} berhasil ditampilkan.`
    );

    return true;

}


// =====================================================
// 6. EVENT NAVIGASI SIDEBAR
// =====================================================

dashboardLink?.addEventListener("click", function (event) {

    event.preventDefault();

    showPage("dashboard");

    displayHistory();

});


analysisLink?.addEventListener("click", function (event) {

    event.preventDefault();

    showPage("analysis");

});


historyLink?.addEventListener("click", function (event) {

    event.preventDefault();

    showPage("history");

    displayHistory();

});


guideLink?.addEventListener("click", function (event) {

    event.preventDefault();

    showPage("guide");

});


document.querySelectorAll("[data-goto]").forEach(function (button) {

    button.addEventListener("click", function () {

        const destination = button.dataset.goto;

        if (destination === "history") {
            displayHistory();
        }

        showPage(destination);

    });

});


backButton?.addEventListener("click", function () {

    const destination = workspaceReturnPage || "analysis";

    showPage(destination);

    if (destination === "history") {
        displayHistory();
    }

});


// =====================================================
// 6A. LOGOUT PRODUCTLENS.AI
// =====================================================

logoutButton?.addEventListener("click", function () {

    const confirmation = confirm(
        "Apakah kamu yakin ingin keluar dari ProductLens.AI?"
    );

    if (!confirmation) {
        return;
    }

    try {

        localStorage.removeItem("productlens_token");
        sessionStorage.removeItem("productlens_token");

        localStorage.removeItem("productlens_user");
        sessionStorage.removeItem("productlens_user");

        console.log(
            "[ProductLens.AI] Pengguna berhasil logout."
        );

    } catch (error) {

        console.error(
            "[ProductLens.AI] Gagal membersihkan sesi pengguna:",
            error
        );

        alert(
            "Terjadi kesalahan saat membersihkan sesi akun."
        );

        return;

    }

    window.location.replace("landing.html");

});


// =====================================================
// 7. MEMBUKA FILE PICKER
// =====================================================

function openFilePicker() {
    fileInput?.click();
}

chooseButton?.addEventListener(
    "click",
    openFilePicker
);

changeButton?.addEventListener(
    "click",
    openFilePicker
);


// =====================================================
// 8. UPLOAD DAN VALIDASI FOTO
// =====================================================

fileInput?.addEventListener("change", function () {

    const file = fileInput.files?.[0];

    if (!file) return;

    if (!ALLOWED_TYPES.includes(file.type)) {

        if (statusMessage) {
            statusMessage.textContent =
                "Format foto tidak didukung. Gunakan JPG, PNG, atau WEBP.";
        }

        fileInput.value = "";

        return;

    }

    if (file.size > MAX_FILE_SIZE) {

        if (statusMessage) {
            statusMessage.textContent =
                "Ukuran foto maksimal 10 MB.";
        }

        fileInput.value = "";

        return;

    }

    if (
        currentImageUrl &&
        currentImageUrl.startsWith("blob:")
    ) {
        URL.revokeObjectURL(currentImageUrl);
    }

    currentImageUrl = URL.createObjectURL(file);

    currentFile = file;

    currentUploadedFile = null;

    currentProductId = null;
    currentProductData = null;

    askedQuestions = [];
    askedQuestionIntents = new Set();
    currentSuggestedQuestions = [];
    selectedSuggestionIntent = null;

    if (imagePreview) {
        imagePreview.src = currentImageUrl;
    }

    if (fileName) {
        fileName.textContent = file.name;
    }

    if (previewArea) {
        previewArea.hidden = false;
    }

    updateProductInformation(
        {},
        file.name,
        "Menunggu analisis AI"
    );

    if (statusMessage) {
        statusMessage.textContent =
            "Foto berhasil dipilih. Klik Analisis Produk untuk melanjutkan.";
    }

    fileInput.value = "";

    console.log(
        "Foto berhasil dipilih:",
        file.name
    );

});


// =====================================================
// 9. HELPER MEMBACA RESPONS BACKEND
// =====================================================

async function readBackendResponse(response) {

    const result = await response.json().catch(function () {
        return {};
    });

    if (!response.ok) {

        throw new Error(
            result.detail ||
            result.message ||
            `Permintaan gagal. HTTP ${response.status}.`
        );

    }

    return result;

}


// =====================================================
// 10. MENGIRIM FOTO KE BACKEND FASTAPI
// =====================================================

async function uploadImageToBackend(file) {

    const formData = new FormData();

    formData.append("file", file);

    let response;

    try {

        response = await fetch(
            `${API_BASE_URL}/upload`,
            {
                method: "POST",
                body: formData
            }
        );

    } catch (error) {

        throw new Error(
            "Tidak dapat terhubung ke backend. " +
            "Pastikan FastAPI berjalan pada " +
            API_BASE_URL +
            ". Detail: " +
            error.message
        );

    }

    const result = await readBackendResponse(response);

    if (!result.filename) {

        throw new Error(
            "Server merespons, tetapi nama file tidak ditemukan."
        );

    }

    return result;

}


// =====================================================
// 11. MENGIRIM NAMA FILE KE ENDPOINT ANALYZE
// =====================================================

async function analyzeImageWithBackend(filename) {

    const formData = new FormData();

    formData.append("filename", filename);

    let response;

    try {

        response = await fetch(
            `${API_BASE_URL}/analyze`,
            {
                method: "POST",
                body: formData
            }
        );

    } catch (error) {

        throw new Error(
            "Tidak dapat menghubungi layanan analisis YOLO26s di backend lokal. " +
            error.message
        );

    }

    return await readBackendResponse(response);

}


// =====================================================
// 12. MEMBACA DATA HASIL ANALISIS PRODUK
// =====================================================

function parseAnalysisObject(value) {

    if (
        value &&
        typeof value === "object" &&
        !Array.isArray(value)
    ) {
        return value;
    }

    if (typeof value !== "string") {
        return {};
    }

    let cleaned = value.trim();

    cleaned = cleaned
        .replace(/^```json\s*/i, "")
        .replace(/^```\s*/i, "")
        .replace(/\s*```$/i, "")
        .trim();

    try {

        const parsed = JSON.parse(cleaned);

        if (
            parsed &&
            typeof parsed === "object" &&
            !Array.isArray(parsed)
        ) {
            return parsed;
        }

    } catch (error) {

        return {};

    }

    return {};

}


function firstAvailableValue(...values) {

    for (const value of values) {

        if (
            value !== null &&
            value !== undefined &&
            String(value).trim() !== ""
        ) {
            return value;
        }

    }

    return "";

}


function parseProductDetails(product = {}, analysis = null) {

    const databaseProduct = product || {};

    const rawData = parseAnalysisObject(
        databaseProduct.raw_analysis
    );

    const analysisData = parseAnalysisObject(
        analysis
    );

    const nestedProduct = (
        databaseProduct.product &&
        typeof databaseProduct.product === "object"
    )
        ? databaseProduct.product
        : {};

    const combined = {
        ...rawData,
        ...analysisData,
        ...nestedProduct,
        ...databaseProduct
    };

    return {
        ...combined,

        product_name: firstAvailableValue(
            combined.product_name,
            combined.name,
            "Produk tidak dikenal"
        ),

        brand: firstAvailableValue(
            combined.brand,
            combined.merek,
            "Tidak diketahui"
        ),

        category: firstAvailableValue(
            combined.category,
            combined.kategori,
            "Tidak diketahui"
        ),

        description: firstAvailableValue(
            combined.description,
            combined.deskripsi,
            "Deskripsi belum tersedia."
        ),

        packaging_info: firstAvailableValue(
            combined.packaging_info,
            combined.packaging,
            combined.informasi_kemasan,
            "Informasi kemasan belum tersedia."
        ),

        conclusion: firstAvailableValue(
            combined.conclusion,
            combined.kesimpulan,
            "Produk berhasil diproses oleh AI."
        )
    };

}


// =====================================================
// 13. MENAMPILKAN INFORMASI PRODUK DI WORKSPACE
// =====================================================

function updateProductInformation(
    product = {},
    filename = "-",
    status = "Menunggu analisis AI"
) {

    const details = parseProductDetails(product);

    if (workspaceFileName) {
        workspaceFileName.textContent = filename || "-";
    }

    if (workspaceProductName) {
        workspaceProductName.textContent = details.product_name;
    }

    if (workspaceProductBrand) {
        workspaceProductBrand.textContent = details.brand;
    }

    if (workspaceProductCategory) {
        workspaceProductCategory.textContent = details.category;
    }

    if (workspaceProductDescription) {
        workspaceProductDescription.textContent = details.description;
    }

    if (workspaceProductPackaging) {
        workspaceProductPackaging.textContent = details.packaging_info;
    }

    if (workspaceProductConclusion) {
        workspaceProductConclusion.textContent = details.conclusion;
    }

    if (analysisStatus) {
        analysisStatus.textContent = "● " + status;
    }

}


// =====================================================
// 14. MEMBUAT TEKS HASIL ANALISIS UNTUK CHAT
// =====================================================

function formatAnalysisForChat(result, product) {

    const analysis = result.analysis;

    const parsedAnalysis = parseAnalysisObject(analysis);

    const productDetails = parseProductDetails(
        product,
        analysis
    );

    const hasAnalysisObject =
        Object.keys(parsedAnalysis).length > 0;

    if (hasAnalysisObject) {

        return [
            `Nama Produk: ${productDetails.product_name}`,
            `Merek: ${productDetails.brand}`,
            `Kategori: ${productDetails.category}`,
            `Deskripsi: ${productDetails.description}`,
            `Informasi Kemasan: ${productDetails.packaging_info}`,
            `Kesimpulan: ${productDetails.conclusion}`
        ].join("\n\n");

    }

    if (typeof analysis === "string" && analysis.trim()) {

        return analysis
            .replace(/\*\*/g, "")
            .trim();

    }

    return [
        `Nama Produk: ${productDetails.product_name}`,
        `Merek: ${productDetails.brand}`,
        `Kategori: ${productDetails.category}`,
        `Deskripsi: ${productDetails.description}`,
        `Informasi Kemasan: ${productDetails.packaging_info}`,
        `Kesimpulan: ${productDetails.conclusion}`
    ].join("\n\n");

}


// =====================================================
// 15. SISTEM REKOMENDASI PERTANYAAN CHATBOT
// =====================================================

// Daftar nama produk makanan dan minuman YOLO26s.
const FOOD_DRINK_PRODUCTS = [
    "Aqua 600ml",
    "Chitato Sapi 35gr",
    "Chitato Sapi 68gr",
    "Coca-Cola",
    "Fanta",
    "Indomie Ayam Bawang",
    "Indomie Goreng",
    "Le Minerale 600ml",
    "Mie Sedaap",
    "Milo 110ml",
    "Potabee",
    "Sariwangi Original",
    "Silverqueen Chunky Bar",
    "Sprite",
    "Teh Kepala Djenggot",
    "Ultramilk 250ml",
    "Ultramilk Coklat 125ml",
    "Ultramilk Strawberry"
];


// Mendeteksi jenis produk berdasarkan nama dan kategori.
function getProductType(product = {}) {

    const category = String(
        product.category || ""
    ).toLowerCase();

    const name = String(
        product.product_name || ""
    ).toLowerCase();

    const description = String(
        product.description || ""
    ).toLowerCase();

    const packaging = String(
        product.packaging_info || ""
    ).toLowerCase();

    const text = `${category} ${name} ${description} ${packaging}`;


    // Makanan dan minuman berdasarkan daftar kelas YOLO26s.
    const isListedFood = FOOD_DRINK_PRODUCTS.some(function (item) {

        return name.includes(item.toLowerCase());

    });

    if (
        isListedFood ||
        /makanan|minuman|air mineral|air minum|mi instan|mie instan|snack|camilan|keripik|susu|cokelat|coklat|teh|minuman berkarbonasi|food|beverage|drink|candy|chocolate|bakery/.test(text)
    ) {
        return "food";
    }


    // Produk perawatan tubuh dan gigi.
    if (
        /closeup|pepsodent|head and shoulders|shampo dove|dove|lifebuoy|pasta gigi|sampo|shampoo|sabun mandi|sabun tubuh|perawatan tubuh|personal care|beauty|kosmetik/.test(text)
    ) {
        return "personal_care";
    }


    // Produk rumah tangga dan kebersihan.
    if (
        /tisu|tissue|deterjen|detergen|sabun cuci|karbol|pewangi|pembersih|cairan pel|disinfektan|household|cleaner/.test(text)
    ) {
        return "household";
    }


    // Produk elektronik.
    if (
        /elektronik|charger|kabel|headset|earphone|smartphone|laptop|mouse|keyboard|baterai|perangkat|electronic|device/.test(text)
    ) {
        return "electronics";
    }


    // Obat dan suplemen.
    if (
        /obat|vitamin|suplemen|tablet|kapsul|sirup|medicine|medication/.test(text)
    ) {
        return "medicine";
    }

    return "general";

}


// Pertanyaan cara pakai yang wajar untuk setiap jenis produk.
const HOW_TO_VERBS = {
    instant_noodles: "memasak",
    tea: "menyeduh",
    snack: "menikmati",
    chocolate: "menikmati"
};


// Membuat bank pertanyaan mengikuti topik FAQ di database.
// Pertanyaan yang datanya tidak ada pada produk tidak ditampilkan.
function getQuestionBank(product = {}) {

    const name = String(
        product.product_name || "produk ini"
    ).trim();

    const isFoodOrDrink = getProductType(product) === "food";

    const specifications = parseAnalysisObject(
        product.specifications
    );

    const howToVerb = isFoodOrDrink
        ? HOW_TO_VERBS[product.product_type] || "menyajikan"
        : "menggunakan";

    const bank = [

        {
            intent: isFoodOrDrink ? "consumption" : "usage",
            text: `Bagaimana cara ${howToVerb} ${name}?`
        },

        {
            intent: "characteristics",
            text: `Apa karakteristik utama ${name}?`
        },

        {
            intent: "storage",
            text: `Bagaimana cara menyimpan ${name}?`
        },

        {
            intent: "inspection",
            text: `Apa yang perlu diperiksa sebelum ${isFoodOrDrink ? "mengonsumsi" : "menggunakan"} ${name}?`
        }

    ];

    if (specifications.net_content) {
        bank.push({
            intent: "net_content",
            text: `Berapa isi bersih ${name}?`
        });
    }

    if (!isFoodOrDrink) {
        bank.push({
            intent: "function",
            text: `Apa kegunaan ${name}?`
        });
    }

    bank.push(
        {
            intent: "packaging",
            text: `Bagaimana kemasan ${name}?`
        },
        {
            intent: "composition",
            text: `Apa komposisi ${name}?`
        }
    );

    if (specifications.allergen_info) {
        bank.push({
            intent: "allergen",
            text: `Apakah ${name} mengandung alergen?`
        });
    }

    if (specifications.warning_info) {
        bank.push({
            intent: "warning",
            text: `Apa peringatan pemakaian ${name}?`
        });
    }

    bank.push({
        intent: "description",
        text: `Apa itu ${name}?`
    });

    return bank;

}


// Membersihkan teks pertanyaan.
function normalizeQuestion(question) {

    return String(question || "")
        .toLowerCase()
        .replace(/[^\p{L}\p{N}\s]/gu, "")
        .replace(/\s+/g, " ")
        .trim();

}


// Mendeteksi topik pertanyaan yang sudah dijawab.
function detectQuestionIntent(question) {

    const text = normalizeQuestion(question);

    const intentPatterns = [

        // Pemeriksaan diletakkan lebih awal agar tidak terbaca
        // sebagai pertanyaan cara penggunaan.
        {
            intent: "inspection",
            pattern: /perlu diperiksa|pemeriksaan|apa yang perlu diperiksa|hal yang perlu dicek|sebelum.*(digunakan|dikonsumsi|dipakai|menggunakan|mengonsumsi)|tanggal kedaluwarsa|kedaluwarsa|expired/
        },

        {
            intent: "allergen",
            pattern: /alergen|alergi/
        },

        {
            intent: "warning",
            pattern: /peringatan|efek samping/
        },

        {
            intent: "net_content",
            pattern: /isi bersih|berat bersih|berapa (isi|berat|volume)|volumenya|beratnya|netto/
        },

        {
            intent: "composition",
            pattern: /komposisi|kandungan|bahan|terbuat dari/
        },

        {
            intent: "characteristics",
            pattern: /karakteristik|ciri utama|ciri ciri|fitur utama/
        },

        {
            intent: "consumption",
            pattern: /mengonsumsi|dikonsumsi|menyajikan|cara konsumsi|penyajian|cara menikmati|memasak|dimasak|menyeduh|diseduh|dimakan|diminum/
        },

        {
            intent: "usage",
            pattern: /menggunakan|digunakan|menyiapkan|cara penggunaan|cara pakai|petunjuk penggunaan|dipakai/
        },

        {
            intent: "storage",
            pattern: /menjaga kualitas|penyimpanan|menyimpan|simpan produk|cara menyimpan|agar awet/
        },

        {
            intent: "function",
            pattern: /fungsi|kegunaan|manfaat|untuk apa|tujuan produk/
        },

        {
            intent: "packaging",
            pattern: /kemasan/
        },

        {
            intent: "description",
            pattern: /^apa itu|jelaskan produk/
        }

    ];

    for (const item of intentPatterns) {

        if (item.pattern.test(text)) {
            return item.intent;
        }

    }

    return null;

}


// Mencatat pertanyaan yang berhasil dijawab.
// explicitIntent digunakan untuk tombol rekomendasi.
function recordAskedQuestion(question, explicitIntent = null) {

    const normalized = normalizeQuestion(question);

    if (!normalized) return;

    const alreadyRecorded = askedQuestions.some(function (item) {

        return normalizeQuestion(item) === normalized;

    });

    if (!alreadyRecorded) {
        askedQuestions.push(question);
    }

    const detectedIntent =
        explicitIntent || detectQuestionIntent(question);

    if (detectedIntent) {
        askedQuestionIntents.add(detectedIntent);
    }

}


// Memulihkan pertanyaan dari riwayat chat.
function restoreAskedQuestionsFromChat() {

    if (!chatMessages) return;

    askedQuestions = [];
    askedQuestionIntents = new Set();

    const previousUserMessages =
        chatMessages.querySelectorAll(".user-message p");

    previousUserMessages.forEach(function (element) {

        const previousQuestion =
            element.textContent.trim();

        if (previousQuestion) {
            recordAskedQuestion(previousQuestion);
        }

    });

}


// Mengambil enam pertanyaan berikutnya yang belum dibahas.
function getNextSuggestedQuestions(product = {}) {

    const questionBank = getQuestionBank(product);

    const availableQuestions = questionBank.filter(function (item) {

        // Topik yang sudah dijawab tidak ditampilkan lagi.
        if (askedQuestionIntents.has(item.intent)) {
            return false;
        }

        // Mencegah pertanyaan yang sama muncul kembali.
        const alreadyAsked = askedQuestions.some(function (question) {

            return normalizeQuestion(question) ===
                normalizeQuestion(item.text);

        });

        return !alreadyAsked;

    });

    // Maksimal enam rekomendasi ditampilkan setiap giliran.
    return availableQuestions.slice(0, 6);

}


// Menampilkan rekomendasi pertanyaan.
function showSuggestedQuestions(product = currentProductData || {}) {

    if (!chatMessages || !chatInput) return;

    // Menghapus rekomendasi sebelumnya.
    chatMessages
        .querySelector(".chat-suggestions")
        ?.remove();

    const questions = getNextSuggestedQuestions(product);

    currentSuggestedQuestions = questions;

    const wrapper = document.createElement("div");

    wrapper.className = "chat-suggestions";


    // Judul rekomendasi.
    const title = document.createElement("p");

    title.className = "chat-suggestions-title";

    const productName = product.product_name &&
        product.product_name !== "Produk tidak dikenal"
        ? product.product_name
        : "produk ini";

    title.textContent =
        `Pertanyaan tentang ${productName}`;

    wrapper.appendChild(title);


    // Jika semua topik sudah dijawab.
    if (questions.length === 0) {

        const emptyMessage = document.createElement("p");

        emptyMessage.className = "chat-suggestions-empty";

        emptyMessage.textContent =
            "Semua topik rekomendasi sudah dibahas. Kamu tetap bisa mengajukan pertanyaan lain tentang produk ini.";

        wrapper.appendChild(emptyMessage);

        chatMessages.appendChild(wrapper);

        scrollToLatestMessage();

        return;

    }


    // Membuat tombol rekomendasi.
    questions.forEach(function (item) {

        const button = document.createElement("button");

        button.type = "button";

        button.className = "chat-suggestion-button";

        button.textContent = item.text;

        button.setAttribute(
            "aria-label",
            `Tanyakan: ${item.text}`
        );

        button.dataset.intent = item.intent;

        button.addEventListener("click", function () {

            if (isTyping || isUploading) return;

            // Simpan intent tombol yang dipilih.
            selectedSuggestionIntent = item.intent;

            // Masukkan pertanyaan ke input.
            chatInput.value = item.text;

            // Kirim pertanyaan ke backend.
            sendMessage();

        });

        wrapper.appendChild(button);

    });


    chatMessages.appendChild(wrapper);

    scrollToLatestMessage();

}


// =====================================================
// 16. PROSES UPLOAD DAN ANALISIS PRODUK
// =====================================================

// Hasil dengan skor di bawah batas ini diberi peringatan.
const LOW_CONFIDENCE_LIMIT = 0.60;

analyzeButton?.addEventListener("click", async function () {

    if (!currentFile || !currentImageUrl) {

        if (statusMessage) {
            statusMessage.textContent =
                "Silakan pilih foto terlebih dahulu.";
        }

        return;

    }

    if (isUploading) return;

    isUploading = true;

    const selectedFile = currentFile;
    const selectedImageUrl = currentImageUrl;

    const originalButtonText =
        analyzeButton.textContent;

    analyzeButton.disabled = true;

    if (chooseButton) chooseButton.disabled = true;
    if (changeButton) changeButton.disabled = true;

    analyzeButton.textContent = "Membuka Workspace...";

    if (statusMessage) {
        statusMessage.textContent =
            "Sedang menyiapkan AI Workspace...";
    }

    try {

        if (
            !workspace ||
            !workspaceImage ||
            !workspaceFileName ||
            !chatMessages
        ) {

            throw new Error(
                "Elemen AI Workspace tidak ditemukan. Periksa index.html."
            );

        }

        workspaceReturnPage = "analysis";

        startNewChatSession();

        workspaceImage.src = selectedImageUrl;
        workspaceImage.alt = selectedFile.name;

        updateProductInformation(
            {},
            selectedFile.name,
            "Menunggu hasil analisis AI"
        );

        if (!showPage("workspace")) {

            throw new Error(
                "AI Workspace gagal dibuka."
            );

        }

        addMessage(
            "Foto sudah dipilih. Saya akan mengunggah dan mengenali produk ini.",
            "ai-message",
            "ProductLens AI"
        );


        // A. UPLOAD FOTO

        analyzeButton.textContent = "Mengunggah Foto...";

        if (statusMessage) {
            statusMessage.textContent =
                "Mengunggah foto ke server...";
        }

        if (analysisStatus) {
            analysisStatus.textContent =
                "● Sedang mengunggah foto ke server...";
        }

        const uploadResult = await uploadImageToBackend(
            selectedFile
        );

        currentUploadedFile = uploadResult;

        addMessage(
            `Foto berhasil diunggah. Nama file server: ${uploadResult.filename}`,
            "ai-message",
            "ProductLens AI"
        );


        // B. ANALISIS FOTO

        analyzeButton.textContent = "Menganalisis Produk...";

        if (statusMessage) {
            statusMessage.textContent =
                "Model YOLO26s sedang mengenali produk...";
        }

        if (analysisStatus) {
            analysisStatus.textContent =
                "● Model YOLO26s sedang menganalisis produk...";
        }

        const analysisResult = await analyzeImageWithBackend(
            uploadResult.filename
        );

        if (analysisResult.success === false) {

            throw new Error(
                "Analisis produk tidak berhasil."
            );

        }


        // C. MENYIMPAN IDENTITAS PRODUK

        const analyzedProduct =
            analysisResult.product || {};

        currentProductId =
            analysisResult.product_id ??
            analyzedProduct.id ??
            analyzedProduct.product_id ??
            null;

        const productDetails = parseProductDetails(
            analyzedProduct,
            analysisResult.analysis
        );

        currentProductData = productDetails;

        if (
            currentProductId !== null &&
            currentProductId !== undefined
        ) {
            saveChatSessionForProduct(currentProductId);
        }

        console.log(
            "[ProductLens.AI] Hasil analisis produk:",
            productDetails
        );

        console.log(
            "[ProductLens.AI] Product ID aktif:",
            currentProductId
        );

        if (
            currentProductId === null ||
            currentProductId === undefined ||
            currentProductId === ""
        ) {

            console.warn(
                "[ProductLens.AI] Backend tidak mengembalikan product_id. " +
                "Rekomendasi frontend tetap dapat berjalan, tetapi konteks database " +
                "spesifik produk perlu diperiksa pada backend."
            );

        }


        // D. MEMPERBARUI PANEL INFORMASI PRODUK

        const confidence =
            analysisResult.detection?.confidence;

        const isLowConfidence =
            typeof confidence === "number" &&
            confidence < LOW_CONFIDENCE_LIMIT;

        updateProductInformation(
            productDetails,
            selectedFile.name,
            isLowConfidence
                ? "Hasil kurang yakin"
                : "Analisis berhasil"
        );


        // E. MENAMPILKAN HASIL ANALISIS DI CHAT

        const analysisText = formatAnalysisForChat(
            analysisResult,
            productDetails
        );

        addMessage(
            analysisText,
            "ai-message",
            "Hasil Analisis ProductLens AI"
        );

        if (isLowConfidence) {

            // Dibulatkan ke bawah agar 59,9% tidak tertulis 60%.
            const score = Math.floor(confidence * 100);

            addMessage(
                `Model YOLO kurang yakin dengan hasil ini (skor ${score}%). ` +
                `Mungkin ini ${productDetails.product_name}, tetapi bisa juga salah. ` +
                "Coba foto ulang lebih dekat, terang, dan tidak buram.",
                "ai-message",
                "⚠️ Periksa kembali hasilnya"
            );

            chatMessages.lastElementChild.classList.add(
                "low-confidence-warning"
            );

        }

        // Menampilkan enam rekomendasi pertama.
        showSuggestedQuestions(productDetails);

        if (statusMessage) {
            statusMessage.textContent = isLowConfidence
                ? `Model YOLO kurang yakin. Mungkin: ${productDetails.product_name}. Coba foto ulang lebih dekat.`
                : `Analisis berhasil! Produk: ${productDetails.product_name}.`;
        }


        // F. MEMPERBARUI RIWAYAT

        await displayHistory();

        console.log(
            "Analisis ProductLens.AI berhasil:",
            analysisResult
        );

    } catch (error) {

        console.error(
            "Kesalahan ProductLens.AI:",
            error
        );

        addMessage(
            `Terjadi kesalahan:\n${error.message}`,
            "ai-message",
            "ProductLens AI"
        );

        if (statusMessage) {
            statusMessage.textContent =
                "Proses gagal: " + error.message;
        }

        if (analysisStatus) {
            analysisStatus.textContent =
                "● Analisis belum berhasil";
        }

    } finally {

        isUploading = false;

        analyzeButton.disabled = false;

        if (chooseButton) chooseButton.disabled = false;
        if (changeButton) changeButton.disabled = false;

        analyzeButton.textContent =
            originalButtonText || "Analisis Produk";

    }

});


// =====================================================
// 17. FORMAT TANGGAL RIWAYAT
// =====================================================

function formatHistoryDate(dateValue) {

    if (!dateValue) {
        return "Tanggal tidak tersedia";
    }

    const date = new Date(dateValue);

    if (Number.isNaN(date.getTime())) {
        return "Tanggal tidak tersedia";
    }

    return date.toLocaleString(
        "id-ID",
        {
            day: "numeric",
            month: "long",
            year: "numeric",
            hour: "2-digit",
            minute: "2-digit"
        }
    );

}


// =====================================================
// 18. MEMBUAT URL FOTO DARI BACKEND
// =====================================================

function getHistoryImageUrl(item) {

    if (item.image_url) {

        if (/^https?:\/\//i.test(item.image_url)) {
            return item.image_url;
        }

        return `${API_BASE_URL}${item.image_url}`;

    }

    if (item.filename) {

        return `${API_BASE_URL}/uploads/${encodeURIComponent(item.filename)}`;

    }

    return "";

}


// =====================================================
// 19. MENAMPILKAN AKTIVITAS TERBARU DASHBOARD
// =====================================================

function renderRecentActivity(history) {

    if (!recentActivity) return;

    recentActivity.innerHTML = "";

    if (!Array.isArray(history) || history.length === 0) {

        recentActivity.innerHTML = `
            <div class="recent-empty">
                <div class="recent-empty-icon">📦</div>
                <p>Belum ada aktivitas analisis.</p>
            </div>
        `;

        return;

    }

    history.slice(0, 3).forEach(function (item) {

        const product = parseProductDetails(
            item.product || {},
            item.product?.raw_analysis
        );

        const row = document.createElement("div");

        row.classList.add("recent-item");


        // Thumbnail

        const thumbnail = document.createElement("div");

        thumbnail.classList.add("recent-thumbnail");

        const imageUrl = getHistoryImageUrl(item);

        if (imageUrl) {

            const image = document.createElement("img");

            image.src = imageUrl;
            image.alt = product.product_name;

            image.onerror = function () {
                thumbnail.textContent = "📦";
            };

            thumbnail.appendChild(image);

        } else {

            thumbnail.textContent = "📦";

        }


        // Informasi produk

        const information = document.createElement("div");

        information.classList.add("recent-info");

        const name = document.createElement("strong");

        name.textContent = product.product_name;

        const detail = document.createElement("small");

        detail.textContent = [
            product.brand,
            product.category
        ]
            .filter(function (value) {

                return value &&
                    value !== "Tidak diketahui";

            })
            .join(" · ") || "Informasi produk";

        const date = document.createElement("small");

        date.classList.add("recent-date");

        date.textContent =
            formatHistoryDate(item.created_at);

        information.appendChild(name);
        information.appendChild(detail);
        information.appendChild(date);


        // Status

        const status = document.createElement("span");

        status.classList.add("recent-status");

        status.textContent = "Selesai";


        row.appendChild(thumbnail);
        row.appendChild(information);
        row.appendChild(status);

        recentActivity.appendChild(row);

    });

}


// =====================================================
// 20. MENAMPILKAN RIWAYAT DARI POSTGRESQL
// =====================================================

async function displayHistory() {

    if (!historyList || !totalHistory || !lastAnalysis) {
        return;
    }

    historyList.innerHTML = `
        <div class="history-empty">
            <div class="empty-icon">⏳</div>
            <h3>Memuat Riwayat</h3>
            <p>Sedang mengambil data dari PostgreSQL...</p>
        </div>
    `;

    try {

        const response = await fetch(
            `${API_BASE_URL}/history?limit=100`
        );

        const result = await readBackendResponse(response);

        const history = Array.isArray(result.history)
            ? result.history
            : [];


        // Statistik Dashboard

        if (totalAnalysisStat) {
            totalAnalysisStat.textContent =
                history.length;
        }


        // Statistik Riwayat

        totalHistory.textContent = history.length;

        if (history.length > 0) {

            lastAnalysis.textContent =
                formatHistoryDate(history[0].created_at);

        } else {

            lastAnalysis.textContent = "Belum ada";

        }


        // Aktivitas Dashboard

        renderRecentActivity(history);


        // Daftar riwayat

        historyList.innerHTML = "";

        if (history.length === 0) {

            historyList.innerHTML = `
                <div class="history-empty">
                    <div class="empty-icon">📁</div>
                    <h3>Belum Ada Riwayat</h3>
                    <p>
                        Produk yang berhasil dianalisis
                        akan muncul di halaman ini.
                    </p>
                </div>
            `;

            return;

        }


        // Menampilkan setiap riwayat

        history.forEach(function (item) {

            const product = parseProductDetails(
                item.product || {},
                item.product?.raw_analysis
            );

            const historyItem = document.createElement("div");

            historyItem.classList.add("history-item");


            // Informasi foto dan produk

            const information = document.createElement("div");

            information.classList.add("history-item-info");


            // Thumbnail

            const imageUrl = getHistoryImageUrl(item);

            if (imageUrl) {

                const thumbnail = document.createElement("img");

                thumbnail.src = imageUrl;
                thumbnail.alt = product.product_name;

                thumbnail.classList.add("history-thumbnail");

                thumbnail.onerror = function () {
                    this.style.display = "none";
                };

                information.appendChild(thumbnail);

            }


            // Detail produk

            const details = document.createElement("div");

            const name = document.createElement("h3");

            name.textContent = product.product_name;

            const brandCategory = document.createElement("p");

            brandCategory.textContent = [
                `Merek: ${product.brand}`,
                `Kategori: ${product.category}`
            ].join(" · ");

            const filename = document.createElement("p");

            filename.textContent =
                `File: ${item.filename || "-"}`;

            const date = document.createElement("p");

            date.textContent =
                formatHistoryDate(item.created_at);

            details.appendChild(name);
            details.appendChild(brandCategory);
            details.appendChild(filename);
            details.appendChild(date);

            information.appendChild(details);


            // Tombol aksi

            const actions = document.createElement("div");

            actions.classList.add("history-item-actions");


            // Tombol buka

            const openButton = document.createElement("button");

            openButton.type = "button";
            openButton.textContent = "Buka";
            openButton.disabled = !item.filename;

            openButton.addEventListener(
                "click",
                function () {
                    openHistoryItem(item);
                }
            );


            // Tombol hapus

            const deleteButton = document.createElement("button");

            deleteButton.type = "button";
            deleteButton.textContent = "Hapus";
            deleteButton.disabled = !item.id;

            deleteButton.addEventListener(
                "click",
                function () {
                    deleteHistoryItem(item.id);
                }
            );

            actions.appendChild(openButton);
            actions.appendChild(deleteButton);

            historyItem.appendChild(information);
            historyItem.appendChild(actions);

            historyList.appendChild(historyItem);

        });

        console.log(
            "Riwayat PostgreSQL berhasil ditampilkan:",
            history.length
        );

    } catch (error) {

        console.error(
            "Gagal menampilkan riwayat:",
            error
        );

        totalHistory.textContent = "-";
        lastAnalysis.textContent = "-";

        if (totalAnalysisStat) {
            totalAnalysisStat.textContent = "-";
        }

        if (recentActivity) {

            recentActivity.innerHTML = `
                <div class="recent-empty">
                    <div class="recent-empty-icon">⚠️</div>
                    <p>
                        Riwayat tidak dapat dimuat.
                        Periksa koneksi backend.
                    </p>
                </div>
            `;

        }

        historyList.innerHTML = `
            <div class="history-empty">
                <div class="empty-icon">⚠️</div>
                <h3>Gagal Memuat Riwayat</h3>
                <p>
                    Tidak dapat mengambil data dari PostgreSQL.
                    Pastikan backend FastAPI sedang berjalan.
                </p>
            </div>
        `;

    }

}


// =====================================================
// 21. MEMBUKA RIWAYAT ANALISIS
// =====================================================

async function openHistoryItem(item) {

    if (!item || !item.filename) {

        alert("Data foto riwayat tidak tersedia.");

        return;

    }

    try {

        if (
            currentImageUrl &&
            currentImageUrl.startsWith("blob:")
        ) {
            URL.revokeObjectURL(currentImageUrl);
        }


        // Data produk

        const product = parseProductDetails(
            item.product || {},
            item.product?.raw_analysis
        );


        // URL foto dari backend

        currentImageUrl = getHistoryImageUrl(item);

        currentFile = null;

        currentUploadedFile = {
            filename: item.filename
        };


        // Identitas produk

        currentProductId =
            item.product_id ||
            item.product?.id ||
            product.id ||
            null;

        currentProductData = product;


        // Menampilkan foto

        if (workspaceImage) {

            workspaceImage.src = currentImageUrl;

            workspaceImage.alt = product.product_name;

        }


        // Menampilkan informasi produk

        updateProductInformation(
            product,
            item.filename,
            "Data dibuka dari riwayat"
        );


        // Workspace berasal dari halaman Riwayat.

        workspaceReturnPage = "history";

        showPage("workspace");


        // Menggunakan sesi milik produk.

        useChatSessionForProduct(currentProductId);


        // Memuat chat.

        await loadChatHistoryFromBackend(true);


        // Mengembalikan konteks produk.

        currentProductId =
            item.product_id ||
            item.product?.id ||
            product.id ||
            null;

        currentProductData = product;


        // Ringkasan riwayat.

        addMessage(
            [
                "Kamu sedang membuka kembali hasil analisis.",
                "",
                `Nama produk: ${product.product_name}`,
                `Merek: ${product.brand}`,
                `Kategori: ${product.category}`,
                `Deskripsi: ${product.description}`,
                `Informasi kemasan: ${product.packaging_info}`,
                `Kesimpulan: ${product.conclusion}`
            ].join("\n"),
            "ai-message",
            "Informasi Produk dari Riwayat"
        );


        // Memulihkan pertanyaan yang sudah dibahas.

        restoreAskedQuestionsFromChat();


        // Menampilkan rekomendasi lanjutan.

        showSuggestedQuestions(product);

        console.log(
            "Riwayat berhasil dibuka:",
            item
        );

        console.log(
            "[ProductLens.AI] Product ID dari riwayat:",
            currentProductId
        );

    } catch (error) {

        console.error(
            "Gagal membuka riwayat:",
            error
        );

        alert(
            "Riwayat tidak dapat dibuka: " +
            error.message
        );

    }

}


// =====================================================
// 22. MENGHAPUS SATU RIWAYAT ANALISIS
// =====================================================

async function deleteHistoryItem(id) {

    const confirmation = confirm(
        "Apakah kamu yakin ingin menghapus riwayat ini?"
    );

    if (!confirmation) return;

    try {

        const response = await fetch(
            `${API_BASE_URL}/history/${encodeURIComponent(id)}`,
            {
                method: "DELETE"
            }
        );

        const result = await readBackendResponse(response);


        // Membersihkan konteks jika foto aktif ikut terhapus.

        if (
            result.image_deleted &&
            currentUploadedFile?.filename === result.filename
        ) {

            if (
                currentImageUrl &&
                currentImageUrl.startsWith("blob:")
            ) {
                URL.revokeObjectURL(currentImageUrl);
            }

            currentImageUrl = null;
            currentFile = null;
            currentUploadedFile = null;

            currentProductId = null;
            currentProductData = null;

            askedQuestions = [];
            askedQuestionIntents = new Set();
            currentSuggestedQuestions = [];
            selectedSuggestionIntent = null;

            workspaceImage?.removeAttribute("src");

            updateProductInformation(
                {},
                "-",
                "Tidak ada produk aktif"
            );

            if (chatMessages) {
                chatMessages.innerHTML = "";
            }

        }


        await displayHistory();

        alert(
            result.message || "Riwayat berhasil dihapus."
        );

        console.log(
            "Riwayat berhasil dihapus:",
            result
        );

    } catch (error) {

        console.error(
            "Gagal menghapus riwayat:",
            error
        );

        alert(
            "Riwayat gagal dihapus: " +
            error.message
        );

    }

}


// =====================================================
// 23. MENGHAPUS SEMUA RIWAYAT ANALISIS
// =====================================================

clearHistoryButton?.addEventListener(
    "click",
    async function () {

        const total = Number(
            totalHistory?.textContent || 0
        );

        if (!Number.isFinite(total) || total <= 0) {

            alert("Belum ada riwayat untuk dihapus.");

            return;

        }

        const confirmation = confirm(
            "Apakah kamu yakin ingin menghapus semua riwayat analisis?"
        );

        if (!confirmation) return;


        clearHistoryButton.disabled = true;

        const originalText =
            clearHistoryButton.textContent;

        clearHistoryButton.textContent = "Menghapus...";

        try {

            const response = await fetch(
                `${API_BASE_URL}/history`,
                {
                    method: "DELETE"
                }
            );

            const result = await readBackendResponse(response);


            // Membersihkan konteks foto aktif.

            if (currentUploadedFile) {

                if (
                    currentImageUrl &&
                    currentImageUrl.startsWith("blob:")
                ) {
                    URL.revokeObjectURL(currentImageUrl);
                }

                currentImageUrl = null;
                currentFile = null;
                currentUploadedFile = null;

                currentProductId = null;
                currentProductData = null;

                askedQuestions = [];
                askedQuestionIntents = new Set();
                currentSuggestedQuestions = [];
                selectedSuggestionIntent = null;

                workspaceImage?.removeAttribute("src");

                updateProductInformation(
                    {},
                    "-",
                    "Tidak ada produk aktif"
                );

                if (chatMessages) {
                    chatMessages.innerHTML = "";
                }

            }


            // Membersihkan pemetaan sesi produk.

            try {

                localStorage.removeItem(
                    CHAT_PRODUCT_SESSION_KEY
                );

            } catch (error) {

                console.warn(
                    "Pemetaan sesi produk tidak dapat dibersihkan:",
                    error
                );

            }


            await displayHistory();

            alert(
                result.message ||
                "Semua riwayat berhasil dihapus."
            );

            console.log(
                "Semua riwayat berhasil dihapus:",
                result
            );

        } catch (error) {

            console.error(
                "Gagal menghapus semua riwayat:",
                error
            );

            alert(
                "Riwayat gagal dihapus: " +
                error.message
            );

        } finally {

            clearHistoryButton.disabled = false;

            clearHistoryButton.textContent =
                originalText || "Hapus Semua";

        }

    }
);


// =====================================================
// 24. MENAMBAHKAN PESAN CHAT
// =====================================================

function addMessage(message, type, sender = "") {

    if (!chatMessages) return;

    const messageElement =
        document.createElement("div");

    messageElement.classList.add(
        "message",
        type
    );


    // Nama pengirim.

    if (sender) {

        const senderElement =
            document.createElement("strong");

        senderElement.textContent = sender;

        messageElement.appendChild(
            senderElement
        );

    }


    // Isi pesan.

    const paragraph =
        document.createElement("p");

    paragraph.textContent =
        String(message ?? "");

    paragraph.style.whiteSpace = "pre-line";

    messageElement.appendChild(
        paragraph
    );

    chatMessages.appendChild(
        messageElement
    );

    scrollToLatestMessage();

}


// =====================================================
// 25. AUTO SCROLL CHAT
// =====================================================

function findChatScrollContainer(element) {

    let currentElement = element;

    while (
        currentElement &&
        currentElement !== document.body &&
        currentElement !== document.documentElement
    ) {

        const style = window.getComputedStyle(
            currentElement
        );

        const overflowY = style.overflowY;

        const canScroll =
            overflowY === "auto" ||
            overflowY === "scroll" ||
            overflowY === "overlay";

        if (
            canScroll &&
            currentElement.scrollHeight >
                currentElement.clientHeight + 2
        ) {
            return currentElement;
        }

        currentElement = currentElement.parentElement;

    }

    return null;

}


function scrollToLatestMessage() {

    if (!chatMessages) return;

    requestAnimationFrame(function () {

        const scrollContainer =
            findChatScrollContainer(chatMessages);

        if (scrollContainer) {

            scrollContainer.scrollTo({
                top: scrollContainer.scrollHeight,
                behavior: "smooth"
            });

        } else {

            chatMessages.scrollIntoView({
                block: "end",
                behavior: "smooth"
            });

        }

    });

}


// =====================================================
// 26. ANIMASI AI SEDANG MENGETIK
// =====================================================

function showTypingIndicator() {

    if (!chatMessages) return null;

    const typingElement =
        document.createElement("div");

    typingElement.classList.add(
        "message",
        "ai-message",
        "typing-indicator"
    );

    typingElement.innerHTML = `
        <strong>ProductLens AI</strong>
        <div class="typing-dots">
            <span></span>
            <span></span>
            <span></span>
        </div>
    `;

    chatMessages.appendChild(
        typingElement
    );

    scrollToLatestMessage();

    return typingElement;

}


// =====================================================
// 27. MEMUAT RIWAYAT CHAT DARI POSTGRESQL
// =====================================================

async function loadChatHistoryFromBackend(forceReload = false) {

    if (!chatMessages) return;

    const sessionId = getCurrentSessionId();

    if (
        !forceReload &&
        chatHistoryLoadedForSession === sessionId
    ) {
        return;
    }

    try {

        const response = await fetch(
            `${API_BASE_URL}/chat/history/${encodeURIComponent(sessionId)}`
        );

        const result = await readBackendResponse(response);

        chatMessages.innerHTML = "";

        askedQuestions = [];
        askedQuestionIntents = new Set();
        currentSuggestedQuestions = [];
        selectedSuggestionIntent = null;

        const messages = Array.isArray(result.messages)
            ? result.messages
            : [];


        // Menampilkan percakapan dari sesi yang dipilih.

        messages.forEach(function (item) {

            const role = item.role === "user"
                ? "user-message"
                : "ai-message";

            addMessage(
                item.message || "",
                role,
                item.role === "user"
                    ? "Kamu"
                    : "ProductLens AI"
            );

            if (item.role === "user" && item.message) {
                recordAskedQuestion(item.message);
            }

        });


        if (messages.length === 0) {

            addMessage(
                "Silakan unggah foto produk untuk memulai analisis atau ajukan pertanyaan tentang produk yang ingin kamu ketahui.",
                "ai-message",
                "ProductLens AI"
            );

        }


        chatHistoryLoadedForSession = sessionId;

        console.log(
            "Riwayat chatbot berhasil dimuat:",
            messages.length,
            "pesan. Session:",
            sessionId
        );

    } catch (error) {

        console.error(
            "Gagal memuat riwayat chatbot:",
            error
        );

        if (chatMessages.children.length === 0) {

            addMessage(
                "Silakan ajukan pertanyaan tentang produk atau unggah foto untuk memulai analisis.",
                "ai-message",
                "ProductLens AI"
            );

        }

    }

}


// =====================================================
// 28. MEMERIKSA KONTEKS PRODUK AKTIF
// =====================================================

function shouldUseCurrentProductContext(message) {

    return (
        currentProductId !== null &&
        currentProductId !== undefined &&
        currentProductId !== ""
    );

}


// =====================================================
// 29. MENGIRIM PESAN KE BACKEND /chat
// AUTOMATIC OLLAMA QWEN3 + POSTGRESQL
// =====================================================

async function sendMessage() {

    if (!chatInput || !sendButton) return;

    const message = chatInput.value.trim();

    if (
        message === "" ||
        isTyping ||
        isUploading
    ) {
        return;
    }

    // Simpan intent rekomendasi yang sedang dipilih.
    // Variabel ini dikosongkan agar tidak terbawa ke pesan berikutnya.
    const intentForThisMessage = selectedSuggestionIntent;

    selectedSuggestionIntent = null;


    // Menghapus rekomendasi lama ketika pengguna mengirim pesan.

    chatMessages
        ?.querySelector(".chat-suggestions")
        ?.remove();


    // 1. MENAMPILKAN PERTANYAAN PENGGUNA

    addMessage(
        message,
        "user-message",
        "Kamu"
    );

    chatInput.value = "";

    isTyping = true;

    sendButton.disabled = true;
    chatInput.disabled = true;

    const typingIndicator = showTypingIndicator();


    // 2. MENYIMPAN IDENTITAS PRODUK AKTIF

    const useCurrentProduct =
        shouldUseCurrentProductContext(message);

    const requestedProductId = useCurrentProduct
        ? currentProductId
        : null;


    try {

        // 3. MENYIAPKAN DATA PERMINTAAN

        const payload = {
            message: message,
            session_id: getCurrentSessionId()
        };

        if (
            requestedProductId !== null &&
            requestedProductId !== undefined
        ) {
            payload.product_id = requestedProductId;
        }


        console.log(
            "[ProductLens.AI] Pertanyaan:",
            message
        );

        console.log(
            "[ProductLens.AI] Session ID:",
            payload.session_id
        );

        console.log(
            "[ProductLens.AI] Product ID dikirim:",
            payload.product_id || "Tidak ada produk aktif"
        );

        console.log(
            "[ProductLens.AI] Konteks produk frontend tersedia:",
            Boolean(currentProductData)
        );


        // 4. MENGHUBUNGI BACKEND FASTAPI

        const response = await fetch(
            `${API_BASE_URL}/chat`,
            {
                method: "POST",

                headers: {
                    "Content-Type": "application/json"
                },

                body: JSON.stringify(payload)
            }
        );

        const result = await readBackendResponse(response);


        // 5. MEMASTIKAN JAWABAN TERSEDIA

        if (!result.success || !result.reply) {

            throw new Error(
                "Backend tidak mengirimkan jawaban chatbot."
            );

        }


        // 6. MEMERIKSA ID PRODUK DARI BACKEND

        let returnedProductId =
            result.product_id ?? null;

        if (
            returnedProductId === null &&
            Array.isArray(result.matched_products) &&
            result.matched_products.length === 1
        ) {
            returnedProductId =
                result.matched_products[0].id ?? null;
        }

        if (
            requestedProductId !== null &&
            requestedProductId !== undefined &&
            returnedProductId !== null &&
            String(requestedProductId) !== String(returnedProductId)
        ) {

            console.error(
                "[ProductLens.AI] PRODUCT ID TIDAK COCOK!",
                {
                    productIdDikirim: requestedProductId,
                    productIdDiterima: returnedProductId,
                    response: result
                }
            );

            throw new Error(
                "Konteks produk dari backend tidak sesuai " +
                "dengan produk yang sedang dibahas. " +
                "Periksa fungsi get_chat_data() pada main.py."
            );

        }


        // 7. MEMERIKSA SUMBER JAWABAN

        const usedDatabaseFallback =
            result.fallback === true ||
            result.mode === "database_fallback";

        let assistantName = "ProductLens AI";

        let assistantReply = result.reply;

        if (usedDatabaseFallback) {

            assistantName = "ProductLens AI • Database";

            assistantReply += (
                "\n\nℹ️ Catatan: Jawaban ini menggunakan " +
                "informasi produk yang tersimpan di PostgreSQL " +
                "karena layanan Ollama Qwen3 sedang tidak tersedia."
            );

            console.log(
                "[ProductLens.AI] Menggunakan PostgreSQL fallback."
            );

        } else {

            assistantName = "ProductLens AI • Ollama Qwen3";

            console.log(
                "[ProductLens.AI] Ollama Qwen3 berhasil menjawab."
            );

        }


        // 8. MENGHAPUS ANIMASI MENGETIK

        typingIndicator?.remove();


        // 9. MEMPERTAHANKAN KONTEKS PRODUK
        //
        // Perbaikan penting:
        // Jangan mengosongkan currentProductData hanya karena backend
        // tidak mengirim product_id pada respons chat.
        //
        // Kalau product_id awal tersedia, pertahankan ID tersebut.
        // Kalau backend mengembalikan ID baru, gunakan ID tersebut.
        // Kalau keduanya tidak tersedia, data produk frontend tetap disimpan.

        if (
            requestedProductId !== null &&
            requestedProductId !== undefined
        ) {

            currentProductId = requestedProductId;

        } else if (
            returnedProductId !== null &&
            returnedProductId !== undefined
        ) {

            currentProductId = returnedProductId;

            saveChatSessionForProduct(currentProductId);

        } else {

            // Tidak lagi menghapus currentProductData.
            // Ini membuat rekomendasi berikutnya tetap bisa ditampilkan.

            console.log(
                "[ProductLens.AI] Backend tidak mengirim product_id. " +
                "Konteks produk frontend tetap dipertahankan."
            );

        }


        // 10. MENAMPILKAN JAWABAN CHATBOT

        addMessage(
            assistantReply,
            "ai-message",
            assistantName
        );


        // Catat pertanyaan hanya setelah backend berhasil menjawab.
        // Jika pertanyaan berasal dari tombol rekomendasi,
        // gunakan intent tombol agar topik pasti ditandai dengan benar.

        recordAskedQuestion(
            message,
            intentForThisMessage
        );


        // Menampilkan rekomendasi berikutnya.
        // Maksimal enam pertanyaan yang topiknya belum dibahas.

        if (currentProductData) {

            showSuggestedQuestions(currentProductData);

        } else {

            console.warn(
                "[ProductLens.AI] Rekomendasi tidak ditampilkan " +
                "karena data produk frontend tidak tersedia."
            );

        }


        // 11. INFORMASI DEBUG

        console.log(
            "[ProductLens.AI] Respons lengkap:",
            result
        );

        console.log(
            "[ProductLens.AI] Product ID aktif:",
            currentProductId
        );

        console.log(
            "[ProductLens.AI] Sumber jawaban:",
            result.source || "Tidak diketahui"
        );

        console.log(
            "[ProductLens.AI] Mode jawaban:",
            result.mode || "Tidak diketahui"
        );

        console.log(
            "[ProductLens.AI] Database fallback:",
            usedDatabaseFallback
        );

        console.log(
            "[ProductLens.AI] Topik yang sudah dibahas:",
            Array.from(askedQuestionIntents)
        );

        console.log(
            "[ProductLens.AI] Sisa rekomendasi:",
            currentSuggestedQuestions.length
        );

    } catch (error) {

        // 12. PENANGANAN ERROR

        console.error(
            "[ProductLens.AI] Chat error:",
            error
        );

        typingIndicator?.remove();

        let errorMessage = error.message ||
            "Terjadi kesalahan saat memproses pertanyaan.";

        if (error instanceof TypeError) {

            errorMessage = (
                "Tidak dapat terhubung ke backend ProductLens.AI. " +
                "Pastikan FastAPI dan PostgreSQL lokal sedang berjalan."
            );

        }

        addMessage(
            `Maaf, pesan belum dapat diproses.\n${errorMessage}`,
            "ai-message",
            "ProductLens AI"
        );


        // Jika gagal, pertanyaan tidak dicatat sebagai topik selesai.
        // Rekomendasi sebelumnya ditampilkan kembali.

        if (currentProductData) {
            showSuggestedQuestions(currentProductData);
        }

    } finally {

        // 13. MENGAKTIFKAN INPUT KEMBALI

        isTyping = false;

        sendButton.disabled = false;
        chatInput.disabled = false;

        chatInput.focus();

    }

}


// =====================================================
// 30. EVENT TOMBOL CHAT
// =====================================================

sendButton?.addEventListener(
    "click",
    sendMessage
);

chatInput?.addEventListener(
    "keydown",
    function (event) {

        if (
            event.key === "Enter" &&
            !event.shiftKey
        ) {

            event.preventDefault();

            sendMessage();

        }

    }
);


// =====================================================
// 31. HALAMAN AWAL
// =====================================================

showPage("dashboard");

displayHistory();

console.log(
    "ProductLens.AI frontend berhasil dijalankan."
);

console.log(
    "Backend API:",
    API_BASE_URL
);


// =====================================================
// 32. PRODUCTLENS.AI - CAMERA LAPTOP INTEGRATION
// Kamera -> Foto -> Preview -> Upload -> YOLO26s
// =====================================================

(function setupProductLensCamera() {

    const openButton = document.getElementById("openCameraButton");
    const cameraPanel = document.getElementById("cameraPanel");
    const video = document.getElementById("cameraVideo");
    const captureButton = document.getElementById("capturePhotoButton");
    const closeButton = document.getElementById("closeCameraButton");
    const cameraMessage = document.getElementById("cameraMessage");

    const cameraFileInput = document.getElementById("fileInput");

    const cameraChooseButton = document.getElementById("chooseButton");
    const cameraChangeButton = document.getElementById("changeButton");

    const cameraStatusMessage = document.getElementById("statusMessage");

    const CAMERA_MAX_SIZE = 10 * 1024 * 1024;

    let stream = null;
    let opening = false;

    // Bertambah setiap kamera ditutup, agar kamera yang masih
    // dalam proses dibuka tidak menyala setelah ditutup.
    let closeCount = 0;


    // Pastikan elemen HTML kamera tersedia.

    if (
        !openButton ||
        !cameraPanel ||
        !video ||
        !captureButton ||
        !closeButton ||
        !cameraMessage ||
        !cameraFileInput
    ) {

        console.warn(
            "[ProductLens.AI] Elemen kamera belum ditemukan. Periksa index.html."
        );

        return;

    }


    // Menampilkan pesan kamera.

    function setMessage(message) {
        cameraMessage.textContent = message;
    }


    // Menghentikan kamera.

    function stopCamera() {

        closeCount += 1;

        if (stream) {

            stream.getTracks().forEach(function (track) {
                track.stop();
            });

            stream = null;

        }

        video.srcObject = null;

        cameraPanel.hidden = true;
        openButton.hidden = false;

        captureButton.disabled = true;

        console.log(
            "[ProductLens.AI] Kamera dihentikan."
        );

    }


    // Membuka kamera laptop.

    async function startCamera() {

        if (
            opening ||
            !navigator.mediaDevices?.getUserMedia
        ) {

            if (!navigator.mediaDevices?.getUserMedia) {

                cameraPanel.hidden = false;

                setMessage(
                    "Browser tidak mendukung kamera. Gunakan localhost atau HTTPS."
                );

            }

            return;

        }


        // Jangan membuka kamera saat analisis berlangsung.

        if (
            typeof isUploading !== "undefined" &&
            isUploading
        ) {
            return;
        }

        opening = true;

        const closeCountAtStart = closeCount;

        openButton.disabled = true;
        cameraPanel.hidden = false;

        captureButton.disabled = true;

        setMessage(
            "Sedang membuka kamera laptop..."
        );

        try {

            stream = await navigator.mediaDevices.getUserMedia({

                video: {
                    width: { ideal: 1280 },
                    height: { ideal: 720 }
                },

                audio: false

            });

            if (closeCount !== closeCountAtStart) {
                stopCamera();
                return;
            }

            video.srcObject = stream;

            await video.play();

            openButton.hidden = true;

            captureButton.disabled = false;

            setMessage(
                "Kamera aktif. Arahkan ke produk lalu tekan Ambil Foto."
            );

            console.log(
                "[ProductLens.AI] Kamera berhasil dibuka."
            );

        } catch (error) {

            // Kamera sudah ditutup pengguna: tidak perlu pesan kesalahan.
            if (closeCount !== closeCountAtStart) {
                stopCamera();
                return;
            }

            console.error(
                "[ProductLens.AI] Kesalahan kamera:",
                error
            );

            if (stream) {

                stream.getTracks().forEach(function (track) {
                    track.stop();
                });

                stream = null;

            }

            video.srcObject = null;

            cameraPanel.hidden = false;
            openButton.hidden = false;

            if (error.name === "NotAllowedError") {

                setMessage(
                    "Izin kamera ditolak. Izinkan akses kamera melalui pengaturan browser."
                );

            } else if (error.name === "NotFoundError") {

                setMessage(
                    "Kamera laptop tidak ditemukan."
                );

            } else if (error.name === "NotReadableError") {

                setMessage(
                    "Kamera sedang digunakan aplikasi lain. Tutup aplikasi kamera lain."
                );

            } else {

                setMessage(
                    "Kamera gagal dibuka: " + error.message
                );

            }

        } finally {

            opening = false;

            openButton.disabled = false;

        }

    }


    // Mengambil foto dari kamera.

    function capturePhoto() {

        if (!stream || !video.videoWidth) {

            setMessage(
                "Kamera belum siap. Silakan tunggu sebentar."
            );

            return;

        }

        captureButton.disabled = true;

        setMessage(
            "Sedang mengambil foto..."
        );

        const canvas = document.createElement("canvas");

        canvas.width = video.videoWidth;
        canvas.height = video.videoHeight;

        const context = canvas.getContext("2d");

        if (!context) {

            captureButton.disabled = false;

            setMessage(
                "Gagal memproses foto."
            );

            return;

        }

        context.drawImage(
            video,
            0,
            0,
            canvas.width,
            canvas.height
        );

        canvas.toBlob(function (blob) {

            if (!blob) {

                captureButton.disabled = false;

                setMessage(
                    "Foto gagal dibuat. Coba kembali."
                );

                return;

            }

            if (blob.size > CAMERA_MAX_SIZE) {

                captureButton.disabled = false;

                setMessage(
                    "Ukuran foto melebihi batas 10 MB."
                );

                return;

            }

            try {

                // Mengubah hasil kamera menjadi file JPG.

                const cameraFile = new File(
                    [blob],
                    "productlens-camera-" + Date.now() + ".jpg",
                    {
                        type: "image/jpeg"
                    }
                );


                // Memasukkan foto ke input upload yang sudah ada.

                const transfer = new DataTransfer();

                transfer.items.add(cameraFile);

                cameraFileInput.files = transfer.files;


                // Memanggil proses preview dan validasi app.js.

                cameraFileInput.dispatchEvent(
                    new Event("change", {
                        bubbles: true
                    })
                );

                if (cameraStatusMessage) {

                    cameraStatusMessage.textContent =
                        "Foto kamera berhasil diambil. Tekan Analisis Produk untuk melanjutkan.";

                }

                setMessage(
                    "Foto berhasil diambil."
                );

                stopCamera();

                console.log(
                    "[ProductLens.AI] Foto kamera siap dianalisis:",
                    cameraFile.name
                );

            } catch (error) {

                console.error(
                    "[ProductLens.AI] Gagal memproses foto:",
                    error
                );

                captureButton.disabled = false;

                setMessage(
                    "Gagal memproses foto: " + error.message
                );

            }

        }, "image/jpeg", 0.90);

    }


    // Tombol kamera.

    openButton.addEventListener(
        "click",
        startCamera
    );


    // Tombol ambil foto.

    captureButton.addEventListener(
        "click",
        capturePhoto
    );


    // Tombol tutup kamera.

    closeButton.addEventListener(
        "click",
        function () {

            stopCamera();

            setMessage(
                "Kamera sudah ditutup."
            );

        }
    );


    // Matikan kamera jika memilih foto dari perangkat.

    cameraChooseButton?.addEventListener(
        "click",
        stopCamera
    );

    cameraChangeButton?.addEventListener(
        "click",
        stopCamera
    );


    // Matikan kamera jika pindah halaman.

    [
        "dashboardLink",
        "historyLink",
        "guideLink",
        "backButton",
        "logoutButton"
    ].forEach(function (id) {

        document.getElementById(id)?.addEventListener(
            "click",
            stopCamera
        );

    });


    // Matikan kamera jika pengguna berpindah melalui tombol data-goto.

    document.querySelectorAll("[data-goto]").forEach(function (button) {

        button.addEventListener("click", function () {

            if (button.dataset.goto !== "analysis") {
                stopCamera();
            }

        });

    });


    // Matikan kamera jika halaman ditinggalkan.

    window.addEventListener(
        "pagehide",
        stopCamera
    );


    // Perbarui keterangan chatbot.

    const chatNote = document.querySelector(".chat-note");

    if (chatNote) {

        chatNote.textContent =
            "Chatbot menggunakan Ollama Qwen3 dan basis data PostgreSQL.";

    }

    console.log(
        "[ProductLens.AI] Integrasi kamera berhasil dimuat."
    );

})();