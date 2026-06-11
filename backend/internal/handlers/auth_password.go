package handlers

import "golang.org/x/crypto/bcrypt"

// hashPassword returns a bcrypt hash at the configured cost.
func hashPassword(plain string, cost int) (string, error) {
	b, err := bcrypt.GenerateFromPassword([]byte(plain), cost)
	return string(b), err
}

// checkPassword compares a plaintext password to a stored bcrypt hash.
func checkPassword(plain, hash string) bool {
	return bcrypt.CompareHashAndPassword([]byte(hash), []byte(plain)) == nil
}
