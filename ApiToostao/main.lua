package.path  = package.path ..
    ";C:/Users/vinia/AppData/Roaming/luarocks/share/lua/5.4/?.lua;C:/Users/vinia/AppData/Roaming/luarocks/share/lua/5.4/?/init.lua"
package.cpath = package.cpath .. ";C:/Users/vinia/AppData/Roaming/luarocks/lib/lua/5.4/?.dll"


local json  = require("dkjson")
local https = require("ssl.https")
local ltn12 = require("ltn12")
print("=====================================\
        Robozinho-Jormungandr        \
=====================================\
Este programa existe com o proposito\
de automatizar o teste a API do\
sistema Toostao (ToostaoAapi).\
Atualmente compativel com a versao\
1.0-Jormungandr\
=====================================")

--local url        = "https://toostao-jormungandr.up.railway.app"--Servidor de Produção
local url        = "http://localhost/toostao/ApiToostao" --Servidor Local
local qtdSuccess = 0
local qtdError   = 0
local VERDE      = "\27[32m"
local VERMELHO   = "\27[31m"
local AZUL       = "\27[34m"
local AMARELO    = "\27[33m"
local RESET      = "\27[0m"

local sendBody   = {
        nome = "João Silva",
        usuario = "joaosilva",
        Email = "joao@email.com",
        senha = "Senha@Forte2026"
}
print()
print("Credencias sendo Utilizadas...")
print(json.encode(sendBody, { indent = true }))

local endPoints = {
        {
                nome = "cadastro",
                methodo = "POST",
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
                methodo = "POST",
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
                                code = 400,
                                message = 'usuario não encontrado'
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
                methodo = "POST",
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
                                code = 400,
                                message = 'usuario não encontrado'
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
                methodo = "POST",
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
                methodo = "POST",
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

for index, endpoint in ipairs(endPoints) do
        local function dispararRequisicao(url, metodo, payloadTabela, tokenJWT)
                local jsonPayload = json.encode(payloadTabela)
                local response_body = {}
                local headers_finais = {
                        ["Content-Type"]   = "application/json",
                        ["Content-Length"] = tostring(#jsonPayload),
                }

                if tokenJWT and tokenJWT ~= "" then
                        headers_finais = {
                                ["Authorization"] = "Bearer " .. tokenJWT,
                        }
                end

                local resultado, code, response_headers, status = https.request({
                        url = url .. endpoint.path,
                        method = metodo or "POST",
                        headers = headers_finais,
                        source = ltn12.source.string(jsonPayload),
                        sink = ltn12.sink.table(response_body)
                })
                local body = table.concat(response_body)
                local dados, _, erro = json.decode(body)
                return tonumber(code), dados
        end
        local textoBase = AMARELO ..
            "===== Inicio dos teste no EndPoint (" .. endpoint.nome .. " - Path:\"" .. endpoint.path .. "\") "
        local faltam = 273 - #textoBase
        local preenchimento = ""
        if faltam > 0 then
                preenchimento = string.rep("=", faltam)
        end
        print("\n" .. textoBase .. preenchimento .. RESET)

        for index, response in ipairs(endpoint.responses) do
                local tempo_inicio = os.clock()

                local code, body = dispararRequisicao(url, "POST", sendBody, nil)

                local tempo_fim = os.clock()
                local tempo_resposta = (tempo_fim - tempo_inicio) * 1000
                if not code then
                        print(AMARELO .. "sem resposta ou servidor not found.." .. RESET .. "Time:" ..
                                tempo_resposta .. "ms")
                else
                        -- 1. IDENTIFICAÇÃO DO TIPO DE RETORNO
                        local eh_resposta_api = false
                        MensagemRecebida = ""

                        if type(body) == "table" then
                                -- Se decodificou como tabela e tem a chave 'mensagem', veio da tua API
                                if body.mensagem then
                                        eh_resposta_api = true
                                        MensagemRecebida = body.menssagem
                                        -- Caso tua API use 'message' em inglês ou outra chave em algumas respostas
                                end
                        end

                        -- Se não for uma resposta estruturada da API e contiver indícios de HTML do CodeIgniter
                        if not eh_resposta_api then
                                local tituloErro = body.message
                                local textoCrash = VERMELHO ..
                                    "Erro interno do Server!.....:" .. RESET.."(" .. "Code: "..code
                                print(textoCrash .. ", Detalhe do Crash: " .. "\""..tituloErro.."\", FileName: ".."\""..body.filename.."\" Line: "..body.line..")"..".Time: " .. tempo_resposta .. "ms")
                                -- Printa as primeiras linhas do erro ou título para você saber onde quebrou no PHP
                                qtdError = qtdError + 1
                        elseif code == response.code then
                                local textoBase = VERDE ..
                                    "Sucesso na resposta esperada:" ..
                                    RESET .. "(Code: " .. response.code .. ", message: \"" .. response.message .. "\")"

                                local faltam = 150 - #textoBase
                                local preenchimento = ""
                                if faltam > 0 then
                                        preenchimento = string.rep(".", faltam)
                                end

                                print(textoBase .. preenchimento .. "Time: " .. tempo_resposta .. "ms" .. RESET)
                                qtdSuccess = qtdSuccess + 1
                        else
                                textoBase = VERMELHO ..
                                    "Erro, resposta esperada.....:" ..
                                    RESET .. "(Code: " .. response.code .. ", message: \"" .. response.message .. "\")"
                                local faltam = 150 - #textoBase
                                local preenchimento = ""
                                if faltam > 0 then
                                        preenchimento = string.rep(".", faltam)
                                end
                                local textoPorra = textoBase ..
                                    preenchimento ..
                                    VERMELHO ..
                                    "RespostaRecebida.:" .. RESET .. "(Code: " .. code .. ", message: \"" .. body.mensagem .. "\")"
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
