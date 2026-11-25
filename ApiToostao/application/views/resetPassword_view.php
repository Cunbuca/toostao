<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reset password</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif;
            background: linear-gradient(135deg, #1f2937, #111827);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        .card {
            background: #ffffff;
            border-radius: 16px;
            padding: 48px 40px;
            max-width: 420px;
            width: 100%;
            text-align: center;
            box-shadow: 0 20px 50px rgba(0, 0, 0, 0.35);
        }

        .icon-wrapper {
            width: 80px;
            height: 80px;
            background: #e0e7ff;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 24px;
        }

        .icon-wrapper svg {
            width: 40px;
            height: 40px;
            stroke: #4f46e5;
        }

        h1 {
            font-size: 22px;
            color: #111827;
            margin-bottom: 8px;
        }

        p.subtitle {
            font-size: 15px;
            color: #6b7280;
            line-height: 1.6;
            margin-bottom: 28px;
        }

        .field {
            text-align: left;
            margin-bottom: 16px;
        }

        .field label {
            display: block;
            font-size: 13px;
            font-weight: 600;
            color: #374151;
            margin-bottom: 6px;
        }

        .field input[type="password"] {
            width: 100%;
            padding: 12px 14px;
            border: 1px solid #e5e7eb;
            border-radius: 10px;
            font-size: 15px;
            font-family: inherit;
            color: #111827;
            transition: border-color 0.15s ease, box-shadow 0.15s ease;
        }

        .field input[type="password"]:focus {
            outline: none;
            border-color: #4f46e5;
            box-shadow: 0 0 0 3px rgba(79, 70, 229, 0.15);
        }

        .field small {
            display: block;
            margin-top: 6px;
            font-size: 12px;
            color: #9ca3af;
        }

        .field small.mismatch {
            color: #dc2626;
        }

        button[type="submit"] {
            width: 100%;
            border: none;
            border-radius: 10px;
            padding: 14px 20px;
            font-size: 15px;
            font-weight: 600;
            cursor: pointer;
            background: #4f46e5;
            color: #ffffff;
            margin-top: 8px;
            transition: transform 0.15s ease, opacity 0.15s ease;
            font-family: inherit;
        }

        button[type="submit"]:hover {
            opacity: 0.9;
        }

        button[type="submit"]:active {
            transform: scale(0.98);
        }

        button[type="submit"]:disabled {
            opacity: 0.6;
            cursor: not-allowed;
        }

        .message {
            display: none;
            margin-top: 20px;
            padding: 14px 16px;
            border-radius: 10px;
            font-size: 14px;
            line-height: 1.5;
            text-align: left;
        }

        .message.show {
            display: block;
        }

        .message.error {
            background: #fee2e2;
            color: #b91c1c;
        }

        .message.success {
            background: #dcfce7;
            color: #15803d;
        }

        .spinner {
            display: inline-block;
            width: 16px;
            height: 16px;
            border: 2px solid rgba(255, 255, 255, 0.4);
            border-top-color: #ffffff;
            border-radius: 50%;
            animation: spin 0.7s linear infinite;
            vertical-align: middle;
            margin-right: 8px;
        }

        @keyframes spin {
            to {
                transform: rotate(360deg);
            }
        }
    </style>
</head>

<body>

    <div class="card">
        <div class="icon-wrapper">
            <svg fill="none" viewBox="0 0 24 24" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <rect x="3" y="11" width="18" height="11" rx="2"></rect>
                <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
            </svg>
        </div>

        <h1>Reset password</h1>
        <p class="subtitle">Create a new secure password for your account.</p>

        <form id="password-reset-form">
            <input type="hidden" id="token" value="<?= htmlspecialchars($token) ?>">
            <input type="hidden" id="user_id" value="<?= htmlspecialchars($user_id) ?>">

            <div class="field">
                <label for="new-password">New password</label>
                <input type="password" id="new-password" placeholder="Enter a new password" required minlength="12" maxlength="100">
                <small>At least 12 characters, with a letter, a number and a special character.</small>
            </div>

            <div class="field">
                <label for="password-confirmation">Confirm new password</label>
                <input type="password" id="password-confirmation" placeholder="Re-enter the new password" required minlength="12" maxlength="100">
                <small id="mismatch-hint" class="mismatch" style="display:none;">Passwords do not match.</small>
            </div>

            <button type="submit" id="btn-submit">Reset password</button>
        </form>

        <div class="message" id="message"></div>
    </div>

    <script>
        const form = document.getElementById('password-reset-form');
        const btn = document.getElementById('btn-submit');
        const messageBox = document.getElementById('message');
        const mismatchHint = document.getElementById('mismatch-hint');

        // Monta a URL a partir do endereço desta própria página, assim a
        // requisição sempre vai para o mesmo servidor que gerou o link,
        // independente do base_url configurado no CodeIgniter.
        const RESET_URL = window.location.origin +
            window.location.pathname.replace(/viewResetPassword\/?$/i, 'resetPassword');

        function showMessage(text, type) {
            messageBox.textContent = text;
            messageBox.className = 'message show ' + type;
        }

        function hideMessage() {
            messageBox.className = 'message';
        }

        function resetButton() {
            btn.disabled = false;
            btn.innerHTML = 'Reset password';
        }

        form.addEventListener('submit', async function(e) {
            e.preventDefault();
            hideMessage();
            mismatchHint.style.display = 'none';

            const token = document.getElementById('token').value;
            const user_id = document.getElementById('user_id').value;
            const passwordInput = document.getElementById('new-password');
            const password = passwordInput.value;
            const passwordConfirmationInput = document.getElementById('password-confirmation');
            const confirmedPassword = passwordConfirmationInput.value;

            if (password !== confirmedPassword) {
                mismatchHint.style.display = 'block';
                return;
            }

            btn.disabled = true;
            btn.innerHTML = '<span class="spinner"></span>Resetting...';

            // 1) Envia a requisição (falha aqui = problema de rede/endereço)
            let res;
            try {
                res = await fetch(RESET_URL, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify({
                        token: token,
                        password: password,
                        password_confirmation: confirmedPassword,
                        user_id: user_id
                    })
                });
            } catch (err) {
                console.error('Network error calling', RESET_URL, err);
                showMessage('Connection error. Could not reach the server. Please try again.', 'error');
                resetButton();
                return;
            }

            // 2) Lê a resposta (falha aqui = servidor respondeu algo que não é JSON)
            const raw = await res.text();
            let data = null;
            try {
                data = JSON.parse(raw);
            } catch (_) {}

            if (data === null) {
                console.error('Non-JSON response from', RESET_URL, 'HTTP', res.status, raw);
                showMessage('Unexpected server response (HTTP ' + res.status + '). Please try again later.', 'error');
                resetButton();
                return;
            }

            if (res.ok) {
                showMessage(data.message || 'Password reset successfully. You can now log in.', 'success');
                form.reset();
                btn.innerHTML = '';
                btn.hidden = true;
                passwordConfirmationInput.value = "•".repeat(password.length);
                passwordInput.value = "•".repeat(password.length);
                passwordConfirmationInput.disabled = true;
                passwordInput.disabled = true;
            } else {
                showMessage(data.message || 'Could not reset your password. Please try again.', 'error');
                resetButton();
            }
        });
    </script>
</body>

</html>