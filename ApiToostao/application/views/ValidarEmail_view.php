</html>

<!DOCTYPE html>
<html lang="pt-BR">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Validar e-mail</title>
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

        <h1>Validar e-mail</h1>
        <p class="subtitle">Valide seu E-mail para poder usar a aplicação.</p>

        <form id="form-redefinir">
            <input type="hidden" id="token" value="<?= htmlspecialchars($token) ?>">

            <button type="submit" id="btn-submit">Validar e-mail</button>
        </form>
        <div class="message" id="message"></div>
    </div>

    <script>
        const form = document.getElementById('form-redefinir');
        const btn = document.getElementById('btn-submit');
        const messageBox = document.getElementById('message');
        const mismatchHint = document.getElementById('mismatch-hint');

        function showMessage(text, type) {
            messageBox.textContent = text;
            messageBox.className = 'message show ' + type;
        }

        function hideMessage() {
            messageBox.className = 'message';
        }

        form.addEventListener('submit', async function(e) {
            const token = document.getElementById('token').value;
            e.preventDefault();
            hideMessage();

            btn.disabled = true;
            btn.innerHTML = '<span class="spinner"></span>Validando...';
            try {
                const res = await fetch('<?= base_url('Controller/ValidarEmail') ?>', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify({
                        token: "123"
                    })
                });

                const data = await res.json();

                if (data.status == 200) {
                    showMessage(data.mensagem || 'E-mail validado com sucesso! Você já pode fazer login.', 'success');
                    form.reset();
                    btn.innerHTML = '';
                    btn.hidden = true;
                } else {
                    showMessage(data.mensagem || 'Não foi possível Validar seu e-mail. Tente novamente.', 'error');
                    btn.disabled = false;
                    btn.innerHTML = 'Validar e-mail';
                }
            } catch (err) {
                showMessage('Erro de conexão com o servidor. Tente novamente.', 'error');
                btn.disabled = false;
                btn.innerHTML = 'Validar e-mail';
            }
        });
    </script>
</body>

</html>