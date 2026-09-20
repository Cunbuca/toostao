print("=====================================\
        Robozinho-Jormungandr        \
=====================================\
Este programa existe com o proposito\
de automatizar o teste a API do\
sistema Toostao (ToostaoAapi).\
Atualmente compativel com a versao\
1.0-Jormungandr\
=====================================")

local url        = "https://toostao-jormungandr.up.railway.app"
local qtdSuccess = 0
local qtdError   = 0
local VERDE      = "\27[32m"
local VERMELHO   = "\27[31m"
local AZUL       = "\27[34m"
local AMARELO    = "\27[33m"
local RESET      = "\27[0m"

local endPoints  = {
        {
                nome = "cadastro",
                path = "/Controller/cadastro",
                responses = {
                        {
                                code = 200,
                                message =
                                "Cadastro realizado, verifique sua caixa de entrada ou ate o spam para confirmar o email"
                        },
                        {
                                code = 400,
                                message = "preencha todos os campos"
                        },
                        {
                                code = 409,
                                message = "Email ja cadastrado"
                        },
                        {
                                code = 409,
                                message = "Usuário ja cadastrado"
                        },
                        {
                                code = 422,
                                message = "Nome, nome de usuário ou email inválidos"
                        },
                        {
                                code = 422,
                                message = "Senha fraca ou inválida"
                        },
                        {
                                code = 500,
                                message = "Erro ao criar usuário"
                        }
                }
        },
        {
                nome = "login",
                path = "/Controller/login",
                responses = {
                        {
                                code = 200,
                                message = "Login realizado"
                        },
                        {
                                code = 400,
                                message = "preencha os campos email e senha"
                        },
                        {
                                code = 401,
                                message = "Senha ou email invalidos"
                        },
                        {
                                code = 401,
                                message = "email ainda nao verificado"
                        },
                        {
                                code = 401,
                                message = "Token expirado"
                        }
                }
        },
        {
                nome = "esqueciSenha",
                path = "/Controller/esqueciSenha",
                responses = {
                        {
                                code = 200,
                                message = "verifique sua caixa de entrada ou ate o spam"
                        },
                        {
                                code = 400,
                                message = "preencha os campos corretamente"
                        },
                        {
                                code = 401,
                                message = "email ainda nao verificado"
                        },
                        {
                                code = 502,
                                message = "Message could not be sent."
                        },
                        {
                                code = 502,
                                message = "erro do servidor de email"
                        }
                }
        },
        {
                nome = "ResetPassword",
                path = "/Controller/ResetPassword",
                responses = {
                        {
                                code = 200,
                                message = "senha trocada"
                        },
                        {
                                code = 400,
                                message = "as senhas não batem"
                        },
                        {
                                code = 400,
                                message = "senha igual a anterior"
                        },
                        {
                                code = 400,
                                message = "usuario não encontrado"
                        },
                        {
                                code = 401,
                                message = "Tempo expirado"
                        },
                        {
                                code = 401,
                                message = "email ainda nao verificado"
                        },
                        {
                                code = 422,
                                message = "senha fraca"
                        },
                        {
                                code = 500,
                                message = "erro ao trocar a senha"
                        }
                }
        },
        {
                nome = "ValidarEmail",
                path = "/Controller/ValidarEmail",
                responses = {
                        {
                                code = 200,
                                message = "conta verificada"
                        },
                        {
                                code = 400,
                                message = "a conta ja foi verificada antes"
                        },
                        {
                                code = 400,
                                message = 'senha igual a anterior'
                        },
                        {
                                code = 400,
                                message = 'usuario não encontrado'
                        },
                        {
                                code = 401,
                                message = "codigo invalido"
                        }
                }
        },
}

package.path     = package.path ..
    ";C:/Users/vinia/AppData/Roaming/luarocks/share/lua/5.4/?.lua;C:/Users/vinia/AppData/Roaming/luarocks/share/lua/5.4/?/init.lua"
package.cpath    = package.cpath .. ";C:/Users/vinia/AppData/Roaming/luarocks/lib/lua/5.4/?.dll"

local http       = require("socket.http")

for index, endpoint in ipairs(endPoints) do
        local textoBase = AMARELO ..
            "===== Inicio dos teste no EndPoint (" .. endpoint.nome .. " - Path:\"" .. endpoint.path .. "\") "
        local faltam = 273 - #textoBase
        local preenchimento = ""
        if faltam > 0 then
                preenchimento = string.rep("=", faltam)
        end
        print("\n" .. textoBase .. preenchimento .. RESET)

        local sendBody =
        [[{
        "nome": "João Silva",
        "usuario": "joaosilvas",
        "Email": "joaos@email.com",
        "senha": "Senha@Forte2026"
}]]
        for index, response in ipairs(endpoint.responses) do
                local tempo_inicio = os.clock()

                --local body, code =
                --    "Cadastro realizado, verifique sua caixa de entrada ou ate o spam para confirmar o email", 200
                --local tempo_resposta = 256.0

                local body, code = http.request(url .. endpoint.path, sendBody)
                local tempo_fim = os.clock()
                local tempo_resposta = (tempo_fim - tempo_inicio) * 1000

                if code == response.code then
                        local textoBase = VERDE ..
                            "Sucesso na resposta esperada:" ..
                            RESET .. "(Code: " .. response.code .. ", " .. response.message .. ")"

                        local faltam = 143 - #textoBase
                        local preenchimento = ""
                        if faltam > 0 then
                                preenchimento = string.rep(".", faltam)
                        end

                        print(textoBase .. preenchimento .. "Time: " .. tempo_resposta .. "ms" .. RESET)
                        qtdSuccess = qtdSuccess + 1
                else
                        textoBase = VERMELHO ..
                            "Erro, resposta esperada.....:" ..
                            RESET .. "(Code: " .. response.code .. ", " .. response.message .. ")"
                        local faltam = 143 - #textoBase
                        local preenchimento = ""
                        if faltam > 0 then
                                preenchimento = string.rep(".", faltam)
                        end
                        local textoPorra = textoBase ..
                            preenchimento ..
                            VERMELHO .. "RespostaRecebida: " .. RESET .. "(Code: " .. code .. ", " .. body .. ")"
                        preenchimento = ""
                        faltam = 274 - #textoPorra
                        if faltam > 0 then
                                preenchimento = string.rep(".", faltam)
                        end
                        print(textoPorra .. preenchimento .. "Time:" .. tempo_resposta .. "ms" .. RESET)

                        qtdError = qtdError + 1
                end
        end
end
local textoBase = AMARELO ..
    "=====  Teste terminado, Resumo "
local faltam = 273 - #textoBase
local preenchimento = ""
if faltam > 0 then
        preenchimento = string.rep("=", faltam)
end
print("\n" .. textoBase .. preenchimento .. RESET)
print(VERMELHO .. "Erros.: " .. qtdError .. RESET)
print(VERDE .. "Certos: " .. qtdSuccess .. RESET)
