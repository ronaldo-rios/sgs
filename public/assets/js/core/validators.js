const PASSWORD_MIN_LENGTH = 6
const PASSWORD_REGEX = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).+$/
const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/

function isEmpty(value) {
    return (value ?? '').trim() === ''
}

function isEmail(value) {
    return EMAIL_REGEX.test(value)
}

function hasMinLength(value, min = PASSWORD_MIN_LENGTH) {
    return (value ?? '').length >= min
}

function isStrongPassword(value) {
    return PASSWORD_REGEX.test(value)
}
