function reject(event, message) {
    event.preventDefault()
    setMsg(message)
}

// Validate a list of required fields ([{ id, label }]).
// Shows a message and returns false on the first empty field.
function requireFields(event, form, fields) {
    for (const { id, label } of fields) {
        const value = form.querySelector('#' + id)?.value ?? ''
        if (isEmpty(value)) {
            reject(event, `Campo ${label} é obrigatório.`)
            return false
        }
    }
    return true
}

// Validate password strength (used only on create / change-password forms;
// edit forms keep the pre-filled hash and must not run this).
function validatePasswordField(event, value) {
    if (!hasMinLength(value)) {
        reject(event, 'Senha deve ter no mínimo 6 caracteres.')
        return false
    }
    if (!isStrongPassword(value)) {
        reject(event, 'Senha deve conter pelo menos uma letra maiúscula, uma letra minúscula e um número.')
        return false
    }
    return true
}

/* ------------------------------------------------------------------ Auth */

const formLogin = document.getElementById('form-login')
if (formLogin) {
    formLogin.addEventListener('submit', (e) => {
        requireFields(e, formLogin, [
            { id: 'user', label: 'usuário' },
            { id: 'password', label: 'senha' },
        ])
    })
}

const formNewUser = document.getElementById('form-newuser')
if (formNewUser) {
    formNewUser.addEventListener('submit', (e) => {
        if (!requireFields(e, formNewUser, [
            { id: 'name', label: 'nome' },
            { id: 'email', label: 'e-mail' },
            { id: 'user', label: 'usuário' },
            { id: 'password', label: 'senha' },
        ])) return

        if (!isEmail(formNewUser.querySelector('#email').value)) return reject(e, 'Informe um e-mail válido.')
        validatePasswordField(e, formNewUser.querySelector('#password').value)
    })
}

const formNewConfirmEmail = document.getElementById('form-new-confirm-email')
if (formNewConfirmEmail) {
    formNewConfirmEmail.addEventListener('submit', (e) => {
        if (!requireFields(e, formNewConfirmEmail, [
            { id: 'emailconfirm', label: 'e-mail para confirmação' },
        ])) return

        if (!isEmail(formNewConfirmEmail.querySelector('#emailconfirm').value)) return reject(e, 'Informe um e-mail válido.')
    })
}

const formRecoverPassword = document.getElementById('recover-password')
if (formRecoverPassword) {
    formRecoverPassword.addEventListener('submit', (e) => {
        if (!requireFields(e, formRecoverPassword, [
            { id: 'emailrecover', label: 'e-mail' },
        ])) return

        if (!isEmail(formRecoverPassword.querySelector('#emailrecover').value)) return reject(e, 'Informe um e-mail válido.')
    })
}

const formUpdatePassword = document.getElementById('update-password')
if (formUpdatePassword) {
    formUpdatePassword.addEventListener('submit', (e) => {
        if (!requireFields(e, formUpdatePassword, [
            { id: 'password', label: 'senha' },
        ])) return

        validatePasswordField(e, formUpdatePassword.querySelector('#password').value)
    })
}

/* ----------------------------------------------------------------- Users */

const formAddUser = document.getElementById('form-adduser')
if (formAddUser) {
    formAddUser.addEventListener('submit', (e) => {
        if (!requireFields(e, formAddUser, [
            { id: 'name', label: 'nome' },
            { id: 'email', label: 'e-mail' },
            { id: 'user', label: 'usuário' },
            { id: 'password', label: 'senha' },
        ])) return

        if (!isEmail(formAddUser.querySelector('#email').value)) return reject(e, 'Informe um e-mail válido.')
        validatePasswordField(e, formAddUser.querySelector('#password').value)
    })
}

const formEditUser = document.getElementById('form-edituser')
if (formEditUser) {
    formEditUser.addEventListener('submit', (e) => {
        if (!requireFields(e, formEditUser, [
            { id: 'name', label: 'nome' },
            { id: 'email', label: 'e-mail' },
            { id: 'user', label: 'usuário' },
        ])) return

        if (!isEmail(formEditUser.querySelector('#email').value)) return reject(e, 'Informe um e-mail válido.')
    })
}

const formEditProfile = document.getElementById('form-editprofiler')
if (formEditProfile) {
    formEditProfile.addEventListener('submit', (e) => {
        if (!requireFields(e, formEditProfile, [
            { id: 'name', label: 'nome' },
            { id: 'email', label: 'e-mail' },
            { id: 'user', label: 'usuário' },
        ])) return

        if (!isEmail(formEditProfile.querySelector('#email').value)) return reject(e, 'Informe um e-mail válido.')
    })
}

/* ------------------------------------------------------------- Page types */

const formAddPageType = document.getElementById('form-addpagetype')
if (formAddPageType) {
    formAddPageType.addEventListener('submit', (e) => {
        requireFields(e, formAddPageType, [{ id: 'type_name', label: 'nome' }])
    })
}

const formEditPageType = document.getElementById('form-editpagetype')
if (formEditPageType) {
    formEditPageType.addEventListener('submit', (e) => {
        requireFields(e, formEditPageType, [{ id: 'type_name', label: 'nome' }])
    })
}

/* ----------------------------------------------------------- Page modules */

const formAddPageModule = document.getElementById('form-addpagemodule')
if (formAddPageModule) {
    formAddPageModule.addEventListener('submit', (e) => {
        requireFields(e, formAddPageModule, [
            { id: 'name_module', label: 'nome' },
            { id: 'type_module', label: 'tipo' },
        ])
    })
}

const formEditPageModule = document.getElementById('form-editpagemodule')
if (formEditPageModule) {
    formEditPageModule.addEventListener('submit', (e) => {
        requireFields(e, formEditPageModule, [
            { id: 'name_module', label: 'nome' },
            { id: 'type_module', label: 'tipo' },
        ])
    })
}

/* ------------------------------------------------------------------ Pages */

const pageFields = [
    { id: 'name_page', label: 'nome da página' },
    { id: 'controller', label: 'classe' },
    { id: 'method', label: 'método' },
    { id: 'controller_in_the_main', label: 'classe no menu' },
    { id: 'method_in_the_main', label: 'método principal' },
    { id: 'page_type_id', label: 'tipo de página' },
    { id: 'page_module_id', label: 'módulo de página' },
    { id: 'public', label: 'pública' },
    { id: 'enable_in_sidebar', label: 'exibir no menu' },
    { id: 'active_status', label: 'status' },
]

const formAddPage = document.getElementById('form-addpage')
if (formAddPage) {
    formAddPage.addEventListener('submit', (e) => {
        requireFields(e, formAddPage, pageFields)
    })
}

const formEditPage = document.getElementById('form-editpage')
if (formEditPage) {
    formEditPage.addEventListener('submit', (e) => {
        requireFields(e, formEditPage, pageFields)
    })
}

/* ---------------------------------------------------------- Access levels */

const formAddAccess = document.getElementById('form-addaccess')
if (formAddAccess) {
    formAddAccess.addEventListener('submit', (e) => {
        requireFields(e, formAddAccess, [{ id: 'name', label: 'nome' }])
    })
}

const formEditAccessLevel = document.getElementById('form-editaccesslevel')
if (formEditAccessLevel) {
    formEditAccessLevel.addEventListener('submit', (e) => {
        requireFields(e, formEditAccessLevel, [{ id: 'name', label: 'nome' }])
    })
}

/* ------------------------------------------------------------ Email config */

const formAddEmailServers = document.getElementById('form-addemailservers')
if (formAddEmailServers) {
    formAddEmailServers.addEventListener('submit', (e) => {
        if (!requireFields(e, formAddEmailServers, [
            { id: 'title', label: 'título do e-mail' },
            { id: 'name', label: 'nome' },
            { id: 'host', label: 'host' },
            { id: 'port', label: 'porta' },
            { id: 'email', label: 'e-mail' },
            { id: 'username', label: 'usuário' },
            { id: 'smtp_secure', label: 'smtp' },
            { id: 'password', label: 'senha' },
        ])) return

        if (!isEmail(formAddEmailServers.querySelector('#email').value)) return reject(e, 'Informe um e-mail válido.')
    })
}

const formEditEmailServers = document.getElementById('form-editemailservers')
if (formEditEmailServers) {
    formEditEmailServers.addEventListener('submit', (e) => {
        if (!requireFields(e, formEditEmailServers, [
            { id: 'title', label: 'título do e-mail' },
            { id: 'name', label: 'nome' },
            { id: 'host', label: 'host' },
            { id: 'email', label: 'e-mail' },
            { id: 'username', label: 'usuário' },
            { id: 'smtp_secure', label: 'smtp' },
        ])) return

        if (!isEmail(formEditEmailServers.querySelector('#email').value)) return reject(e, 'Informe um e-mail válido.')
    })
}

/* ---------------------------------------------------- Image field (users) */

function inputFileValImg() {
    const image = document.querySelector('#image')
    if (!image) return

    const filePath = image.value
    const allowedExtensions = /(\.jpg|\.jpeg|\.png)$/i

    if (!allowedExtensions.exec(filePath)) {
        image.value = ''
        setMsg('Erro: Necessário selecionar uma imagem JPG ou PNG!')
        return
    }

    previewImage(image)
}

function previewImage(image) {
    if (image.files && image.files[0]) {
        const reader = new FileReader()
        reader.onload = function (e) {
            document.getElementById('preview-img').innerHTML =
                "<img src='" + e.target.result + "' alt='Imagem' style='width: 100px;'>"
        }
        reader.readAsDataURL(image.files[0])
    }
}
