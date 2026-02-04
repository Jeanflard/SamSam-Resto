# --- CONFIGURATION DE L'ENCODAGE (Pour les emojis dans VS Code) ---
$OutputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[Console]::InputEncoding = [System.Text.Encoding]::UTF8

# --- CONFIGURATION ---
$VERSION = "v4" 
$IMAGE_NAME = "samsam-cuisine:$VERSION"

Write-Host "`n🚀 DÉBUT DE LA MISSION : PROMOTION SAM SAM-RESTO $VERSION" -ForegroundColor Cyan

# 1. CONSTRUCTION (Docker Build)
Write-Host "🏗️ 1. Préparation de la nouvelle brigade ($IMAGE_NAME)..." -ForegroundColor Yellow
docker build -t $IMAGE_NAME .

# 2. DÉPLOIEMENT AU LABO (Test)
Write-Host "🧪 2. Envoi au local de TEST (Port 9090)..." -ForegroundColor Yellow
kubectl create namespace samsam-test --dry-run=client -o yaml | kubectl apply -f -

# Correction de l'erreur ici : on applique d'abord le fichier, puis on change l'image
kubectl apply -f samsam-chef.yaml -n samsam-test
kubectl set image deployment/samsam-chef samsam-equipier=$IMAGE_NAME -n samsam-test
kubectl apply -f samsam-comptoir-test.yaml

Write-Host "✅ TEST DÉPLOYÉ ! Vérifiez sur http://localhost:9090" -ForegroundColor Green

# 3. PAUSE DE SÉCURITÉ
$confirmation = Read-Host "La recette est-elle validée ? (Tapez 'OK' pour envoyer en PROD)"
if ($confirmation -ne "OK") {
    Write-Host "❌ Déploiement annulé." -ForegroundColor Red
    exit
}

# 4. DÉPLOIEMENT AU RESTO OFFICIEL (Prod)
Write-Host "🏁 4. Envoi au restaurant officiel (Port 8080)..." -ForegroundColor Yellow

# On s'assure que le déploiement existe, puis on change l'image
kubectl apply -f samsam-chef.yaml
kubectl set image deployment/samsam-chef samsam-equipier=$IMAGE_NAME
kubectl apply -f samsam-comptoir.yaml

Write-Host "🎊 FÉLICITATIONS ! La version $VERSION est en ligne sur http://localhost:8080" -ForegroundColor Green