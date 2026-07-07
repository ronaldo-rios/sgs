if (window.history.replaceState) {
    window.history.replaceState(null, null, window.location.href)
}

const ALERT_AUTO_HIDE_MSG = 5000

function scheduleAlertRemoval(alertEl) {
    if (!alertEl?.classList?.contains('alert')) return
    setTimeout(() => alertEl.remove(), ALERT_AUTO_HIDE_MSG)
}

function setMsg(text, isError = true) {
    const el = document.getElementById('msg')
    if (!el) return
    const box = document.createElement('div')
    box.className = isError ? 'alert alert-danger' : 'alert alert-success'
    box.textContent = text
    el.replaceChildren(box)
    scheduleAlertRemoval(box)
}

document.querySelectorAll('.alert').forEach((node) => scheduleAlertRemoval(node))
