let cleanedKey = inputKey.trimmingCharacters(in: .whitespacesAndNewlines)
let validKeys = ["KEY_CU_NEU_CO", "tun"]

if validKeys.contains(cleanedKey) {
    isUnlocked = true
    showError = false
} else {
    showError = true
}
