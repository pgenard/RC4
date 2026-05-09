# Python3 program for the above approach
# of RC4 algorithm

# Function for encryption
def encryption():

    global key, plain_tpdfext, n

    # Given text and key
    plain_text = "0123456789abcdef"
    key = "0123456789abcdef0123456789abcdef"

    # n is the no: of bits to
    # be considered at a time
    # n = 4

    print("Plaintext :", plain_text)
    print("Key :", key)

    # The initial state vector array
    S = [i for i in range(0, 256)]
    print("S : " + ''.join(f'{i:1x}'.zfill(2) for i in S), end='\n')
    print("S : " + ''.join(f'{i:1x}'.zfill(2) for i in S), end='\n')

    key_list = [key[i:i+2] for i in range(0, len(key), 2)]

    print("len(key_list) : " + str(len(key_list)))
    
    # Convert to key_stream to decimal
    for i in range(len(key_list)):
        key_list[i] = int(key_list[i], 16)

    # Convert to plain_text to decimal
    global pt

    pt = [plain_text[i:i+2] for i in range(0, len(plain_text), 2)]

    for i in range(len(pt)):
        pt[i] = int(pt[i], 16)

    print("Plaintext : " + ''.join(f'{i:1x}'.zfill(2) for i in pt), end='\n')
    print("Key : " + ''.join(f'{i:1x}'.zfill(2) for i in key_list), end='\n')

    # Perform the KSA algorithm
    def KSA():
        j = 0
        N = len(S)

        # Iterate over the range [0, N]
        for i in range(0, N):

            # Find the key
            j = (j + S[i] + key_list[i % 16]) % N
            print('i, j = ' + str(i) + ', ' + str(j) + ' || T = ' + str(key_list[i % 16]) + ' || S[i], S[j] = ' + str(S[i]) + ', ' + str(S[j]))
            # Update S[i] and S[j]
            S[i], S[j] = S[j], S[i]

        initial_permutation_array = S

        print(" ")
        print("The initial permutation array is : " + ''.join(f'{i:1x}'.zfill(2) for i in S), end="\n")

    print("KSA iterations : ")
    KSA()
    print(" ")

    # Perform PGRA algorithm
    def PGRA():

        N = len(S)
        i = j = 0
        global key_stream
        key_stream = []

        # Iterate over [0, length of pt]
        for k in range(0, len(pt)):
            print('Key_Stream: ' + ''.join(f'{i:1x}'.zfill(2) for i in key_stream), end='\n')
        
            i = (i + 1) % N
            j = (j + S[i]) % N

            # Update S[i] and S[j]
            S[i], S[j] = S[j], S[i]
            # print(k, "S ", end="")
            # print('' + ''.join(f'{i:1x}'.zfill(2) for i in S), end="")
            # print('')
            t = (S[i]+S[j]) % N
            key_stream.append(S[t])

        # Print the key stream
        print('Key_Stream: ' + ''.join(f'{i:1x}'.zfill(2) for i in key_stream), end='\n')

    print("PGRA_Iterations: ")
    PGRA()

    # Performing XOR between generated
    # key stream and plain text
    def XOR():
        global cipher_text
        cipher_text = []
        for i in range(8):
            c = key_stream[i] ^ pt[i]
            cipher_text.append(c)

    XOR()
    print('Cipher_Text: ' + ''.join(f'{i:1x}'.zfill(2) for i in cipher_text), end='\n')

encryption()

print("---------------------------------------------------------")
