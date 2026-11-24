package.path  = package.path ..
    ";C:/Users/vinia/AppData/Roaming/luarocks/share/lua/5.4/?.lua;C:/Users/vinia/AppData/Roaming/luarocks/share/lua/5.4/?/init.lua"
package.cpath = package.cpath .. ";C:/Users/vinia/AppData/Roaming/luarocks/lib/lua/5.4/?.dll"


local json  = require("dkjson")
local https = require("ssl.https")
local ltn12 = require("ltn12")
print("=====================================\
        Robozinho-Jormungandr        \
=====================================\
This program exists to\
automate API testing for the\
Toostao system (ToostaoAapi).\
Currently compatible with version\
1.0-Jormungandr\
=====================================")

--local url        = "https://toostao-jormungandr.up.railway.app" --Production server
local url        = "http://localhost/toostao/ApiToostao" --Local server
local successCount = 0
local errorCount   = 0
local GREEN      = "\27[32m"
local RED   = "\27[31m"
local BLUE       = "\27[34m"
local YELLOW    = "\27[33m"
local RESET      = "\27[0m"

local sendBody   = {
        name = "John Smith",
        username = "johnsmith",
        email = "john@example.com",
        password = "StrongPassword@2026"
}
print()
print("Using test credentials...")
print(json.encode(sendBody, { indent = true }))

local endpoints = {
        {
                name = "register",
                method = "POST",
                path = "/Controller/register",
                responses = {
                        {
                                code = 200,
                                message =
                                "Registration completed. Check your inbox or spam folder to verify your email."
                        },
                        {
                                code = 400,
                                message = "Please fill in all fields"
                        },
                        {
                                code = 409,
                                message = "Email is already registered"
                        },
                        {
                                code = 409,
                                message = "Username is already registered"
                        },
                        {
                                code = 422,
                                message = "Name, username, or email is invalid"
                        },
                        {
                                code = 422,
                                message = "Password is weak or invalid"
                        },
                        {
                                code = 500,
                                message = "Error creating user"
                        }
                }
        },
        {
                name = "login",
                method = "POST",
                path = "/Controller/login",
                responses = {
                        {
                                code = 200,
                                message = "Login successful"
                        },
                        {
                                code = 400,
                                message = "Please enter your email and password"
                        },
                        {
                                code = 400,
                                message = 'User not found'
                        },
                        {
                                code = 401,
                                message = "Invalid email or password"
                        },
                        {
                                code = 401,
                                message = "Email address has not been verified"
                        },
                        {
                                code = 401,
                                message = "Token has expired"
                        }
                }
        },
        {
                name = "requestPasswordReset",
                method = "POST",
                path = "/Controller/requestPasswordReset",
                responses = {
                        {
                                code = 200,
                                message = "Check your inbox or spam folder."
                        },
                        {
                                code = 400,
                                message = "Please fill in all fields"
                        },
                        {
                                code = 400,
                                message = 'User not found'
                        },
                        {
                                code = 401,
                                message = "Email address has not been verified"
                        },
                        {
                                code = 502,
                                message = "Message could not be sent."
                        },
                        {
                                code = 502,
                                message = "SMTP/Resend server failure"
                        }
                }
        },
        {
                name = "resetPassword",
                method = "POST",
                path = "/Controller/resetPassword",
                responses = {
                        {
                                code = 200,
                                message = "Password changed successfully"
                        },
                        {
                                code = 400,
                                message = "Passwords do not match"
                        },
                        {
                                code = 400,
                                message = "The new password must differ from the current password"
                        },
                        {
                                code = 400,
                                message = "User not found"
                        },
                        {
                                code = 401,
                                message = "Token has expired"
                        },
                        {
                                code = 401,
                                message = "Email address has not been verified"
                        },
                        {
                                code = 422,
                                message = "Password is weak or invalid"
                        },
                        {
                                code = 500,
                                message = "Error updating password"
                        }
                }
        },
        {
                name = "verifyEmail",
                method = "POST",
                path = "/Controller/verifyEmail",
                responses = {
                        {
                                code = 200,
                                message = "Account verified"
                        },
                        {
                                code = 400,
                                message = "The account has already been verified"
                        },
                        {
                                code = 400,
                                message = 'Please fill in all fields'
                        },
                        {
                                code = 400,
                                message = 'User not found'
                        },
                        {
                                code = 401,
                                message = "Invalid token"
                        }
                }
        },
}

for _, endpoint in ipairs(endpoints) do
        local function sendRequest(requestUrl, method, payload, token)
                local jsonPayload = json.encode(payload)
                local responseBody = {}
                local requestHeaders = {
                        ["Content-Type"]   = "application/json",
                        ["Content-Length"] = tostring(#jsonPayload),
                }

                if token and token ~= "" then
                        requestHeaders = {
                                ["Authorization"] = "Bearer " .. token,
                        }
                end

                local _, code = https.request({
                        url = requestUrl .. endpoint.path,
                        method = method or "POST",
                        headers = requestHeaders,
                        source = ltn12.source.string(jsonPayload),
                        sink = ltn12.sink.table(responseBody)
                })
                local body = table.concat(responseBody)
                local decodedBody = json.decode(body)
                return tonumber(code), decodedBody
        end
        local base_text = YELLOW ..
            "===== Starting endpoint test (" .. endpoint.name .. " - Path:\"" .. endpoint.path .. "\") "
        local remaining_length = 273 - #base_text
        local padding = ""
        if remaining_length > 0 then
                padding = string.rep("=", remaining_length)
        end
        print("\n" .. base_text .. padding .. RESET)

        for _, expectedResponse in ipairs(endpoint.responses) do
                local start_time = os.clock()

                local code, body = sendRequest(url, endpoint.method, sendBody, nil)

                local end_time = os.clock()
                local response_time = (end_time - start_time) * 1000
                if not code then
                        print(YELLOW .. "No response or server not found." .. RESET .. "Time:" ..
                                response_time .. "ms")
                else
                        local is_api_response = false
                        local receivedMessage = ""

                        if type(body) == "table" then
                                if body.message then
                                        is_api_response = true
                                        receivedMessage = body.message
                                end
                        end

                        if not is_api_response then
                                local errorTitle = body.message
                                local crashText = RED ..
                                    "Internal server error:" .. RESET .. "(" .. "Code: " .. code
                                print(crashText .. ", Crash details: " .. "\"" .. errorTitle .. "\", File: \"" .. body.filename .. "\" Line: " .. body.line .. ". Time: " .. response_time .. "ms")
                                errorCount = errorCount + 1
                        elseif code == expectedResponse.code then
                                local base_text = GREEN ..
                                    "Expected response received:" ..
                                    RESET .. "(Code: " .. expectedResponse.code .. ", message: \"" .. expectedResponse.message .. "\")"

                                local remaining_length = 150 - #base_text
                                local padding = ""
                                if remaining_length > 0 then
                                        padding = string.rep(".", remaining_length)
                                end

                                print(base_text .. padding .. "Time: " .. response_time .. "ms" .. RESET)
                                successCount = successCount + 1
                        else
                                base_text = RED ..
                                    "Unexpected response:" ..
                                    RESET .. "(Code: " .. expectedResponse.code .. ", message: \"" .. expectedResponse.message .. "\")"
                                local remaining_length = 150 - #base_text
                                local padding = ""
                                if remaining_length > 0 then
                                        padding = string.rep(".", remaining_length)
                                end
                                local mismatch_text = base_text ..
                                    padding ..
                                    RED ..
                                    "Received response:" .. RESET .. "(Code: " .. code .. ", message: \"" .. receivedMessage .. "\")"
                                padding = ""
                                remaining_length = 274 - #mismatch_text
                                if remaining_length > 0 then
                                        padding = string.rep(".", remaining_length)
                                end
                                print(mismatch_text .. padding .. "Time:" .. response_time .. "ms" .. RESET)

                                errorCount = errorCount + 1
                        end
                end
        end
end
local base_text = YELLOW ..
    "=====  Test completed. Summary "
local remaining_length = 273 - #base_text
local padding = ""
if remaining_length > 0 then
        padding = string.rep("=", remaining_length)
end
print("\n" .. base_text .. padding .. RESET)
print(RED .. "Errors: " .. errorCount .. RESET)
print(GREEN .. "Passed: " .. successCount .. RESET)
