module Hamming

export Message, Codeword
export encode, decode, gen_HammingCode

struct HammingCode
    n::Int
    k::Int
    r::Int
    gen_mat::Matrix{Bool}
    par_mat::Matrix{Bool}
end

struct Message
    bits::BitVector
end

struct Codeword
    bits::BitVector
end

function parity_find(message_len::Int)
    r = 1
    while 2^r - r - 1 < message_len
        r+= 1
    end
    return r
end

function gen_HammingCode(message_len::Int)
    # Parameters
    r = parity_find(message_len)
    n = Int(2^r - 1)
    k = Int(n - r)
    # Matrices
    H = Matrix{Bool}(undef, r, n)
    # We are making H in non-canonical form 
    for j in 1:n
        for i in 1:r
            H[i, j] = ((j>>(i-1)) & 1) == 1
        end
    end
    # Converting H to canconical form where H = [ Pᵀ | Iᵣ ]
    parity_bit = [2^i for i in 0:(r-1)]
    message_bit = Int[]
    for j in 1:n
        if j ∉ parity_bit
            push!(message_bit, j)
        end
    end
    H_canon = Matrix{Bool}(undef, r, n)
    for i in 1:r
        H_canon[i, 1:k] = H[i, message_bit]
        H_canon[i, k+1:n] = H[i, parity_bit]
    end
    # println(H[1, :])
    # println(H[2, :])
    # println(H[3, :])
    # println(H_canon[1, :])
    # println(H_canon[2, :])
    # println(H_canon[3, :])

    # Constructing G matrix = [Iₖ | P]
    G = falses(k, n)
    # println(G)
    Pᵀ = H_canon[:, 1:k]
    P = transpose(Pᵀ)
    # println(P)
    for i in 1:k
        G[i, message_bit[i]] = 1
    end
    for i in 1:k
        for j in 1:r
            G[i, parity_bit[j]] = P[i, j]
        end
    end

    return HammingCode(n, k, r, G, H)
end


function encode(code::HammingCode, msg::Message)::Codeword
    # Padding in msg to equate k
    bits = msg.bits
    if length(bits) < code.k
        bits = vcat(falses(code.k - length(bits)), bits)
    elseif length(bits) > code.k
        error("Message too long!")
    end
    codeword = falses(code.n)
    # @show code.gen_mat[:, 1] bits
    for i in 1:code.n
        mod_sum = false
        for j in 1:code.k
            mod_sum ⊻= code.gen_mat[j, i] & bits[j]
        end
        codeword[i] = mod_sum
    end
    return Codeword(codeword)
end

function decode(code::HammingCode, cw::Codeword)::Message
    bits = copy(cw.bits)
    syndrome = falses(code.r)
    for i in 1:code.r
        mod_sum = false
        for j in 1:code.n
            mod_sum ⊻= code.par_mat[i, j] & bits[j]
        end
        syndrome[i] = mod_sum
    end
    reverse!(syndrome)

    # Construct Message and find Message bits
    parity_bit = [2^i for i in 0:(code.r-1)]
    message_bit = Int[]
    for j in 1:code.n
        if j ∉ parity_bit
            push!(message_bit, j)
        end
    end
    # @show(syndrome)

    if any(syndrome)
        # println("Found Error in Codeword")
        # Applying recursive adding so 101 would be done as 2*(2*1 + 0) + 1
        pos = foldl((b,a) -> 2b + a, syndrome)
        @assert (pos >= 1 && pos <= code.n)
        # println("Flipping bit at position: ", pos)
        bits[pos] ⊻= true
    end

    msg = bits[message_bit]

    return Message(msg)
end

end