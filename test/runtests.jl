using ForwardErrorCorrection.Hamming
using Test

# In Julia 2 Structs are equal only if they occupy same memory
# So we define a new rule which explains how to use == 
import Base: ==
==(a::Message, b::Message) = a.bits == b.bits
==(a::Codeword, b::Codeword) = a.bits == b.bits

@testset "Matrix Construction" begin
    code = gen_HammingCode(4)    # Hamming(7,4)

    # Basic structural tests
    @test size(code.par_mat) == (code.r, code.n)
    @test size(code.gen_mat) == (code.k, code.n)

    # H[ :, j ] is binary representation of j
    @test code.par_mat[:,1] == BitVector([1,0,0])
    @test code.par_mat[:,3] == BitVector([1,1,0])
end

@testset "Encode and Decode Tests" begin
    code = gen_HammingCode(4)
    msg  = Message(BitVector([1,0,1,1]))
    cw = encode(code, msg)

    @test cw.bits == BitVector([0,1,1,0,0,1,1])

    #decode
    cw.bits[4] ⊻= true
    output = decode(code, cw)

    @test output == msg

    # Part 2
    code_2 = gen_HammingCode(11)
    msg_2 = Message(BitVector([1,0,1,1,1,0,1,1,1,0,1]))
    cw_2 = encode(code_2, msg_2)

    @test cw_2.bits == BitVector([0,1,1,1,0,1,1,1,1,0,1,1,1,0,1])

    #decode
    cw_2.bits[7] ⊻= true
    output_2 = decode(code_2, cw_2)

    @test output_2 == msg_2
end


