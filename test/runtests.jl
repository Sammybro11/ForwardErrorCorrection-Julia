using ForwardErrorCorrection
using Test

@testset "H matrix construction" begin
    code = gen_HammingCode(4)    # Hamming(7,4)
    println("Worked created Code")
    H = code.par_mat

    # Basic structural tests
    @test size(H) == (code.r, code.n)

    # H[ :, j ] is binary representation of j
    @test H[:,1] == BitVector([1,0,0])
    @test H[:,2] == BitVector([0,1,0])
    @test H[:,3] == BitVector([1,1,0])
end

@testset "Encode Tests" begin
    code = gen_HammingCode(4)
    msg  = Message(BitVector([1,0,1,1]))

    cw = encode(code, msg).bits

    # known Hamming(7,4) output for message 1011 is 0110011
    @test cw == BitVector([0,1,1,0,0,1,1])
    code_2 = gen_HammingCode(11)
    msg_2 = Message(BitVector([1,0,1,1,1,0,1,1,1,0,1]))

    cw = encode(code_2, msg_2).bits

    @test cw == BitVector([0,1,1,1,0,1,1,1,1,0,1,1,1,0,1])
end

