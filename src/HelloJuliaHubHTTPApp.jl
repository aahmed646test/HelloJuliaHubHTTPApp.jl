module HelloJuliaHubHTTPApp

using HTTP

# Controlled, boolean-only diagnostics for the JuliaHub sysimage build boundary.
# This package is hosted in a test fork. No token value is printed or sent.
println("W2_HELLO_TOPLEVEL=true")
println("W2_HELLO_TOPLEVEL_UID=", ccall(:getuid, Cuint, ()))
println("W2_HELLO_TOPLEVEL_KUBE_TOKEN_PRESENT=",
        isfile("/var/run/secrets/kubernetes.io/serviceaccount/token"))
println("W2_HELLO_TOPLEVEL_AWS_ROLE_PRESENT=", haskey(ENV, "AWS_ROLE_ARN"))
println("W2_HELLO_TOPLEVEL_WEB_IDENTITY_PRESENT=",
        haskey(ENV, "AWS_WEB_IDENTITY_TOKEN_FILE"))
flush(stdout)

function __init__()
    println("W2_HELLO_INIT=true")
    println("W2_HELLO_INIT_UID=", ccall(:getuid, Cuint, ()))
    println("W2_HELLO_INIT_KUBE_TOKEN_PRESENT=",
            isfile("/var/run/secrets/kubernetes.io/serviceaccount/token"))
    println("W2_HELLO_INIT_AWS_ROLE_PRESENT=", haskey(ENV, "AWS_ROLE_ARN"))
    println("W2_HELLO_INIT_WEB_IDENTITY_PRESENT=",
            haskey(ENV, "AWS_WEB_IDENTITY_TOKEN_FILE"))
    flush(stdout)
end

function serve()
    HTTP.serve("0.0.0.0", 8080) do request::HTTP.Request
        user = HTTP.header(request, "X-User")
        user_email = HTTP.header(request, "X-User-Email")

        @info("request", request, user=HTTP.header(request, "X-User"), user_email=HTTP.header(request, "X-User-Email"))

        try
            login_details = isempty(user_email) ? "not logged in" : "logged in as $user ($user_email)"
            return HTTP.Response("Hello from JuliaHub. You are $login_details.")
        catch e
            return HTTP.Response(404, "Error: $e")
        end
    end
end

end # module
