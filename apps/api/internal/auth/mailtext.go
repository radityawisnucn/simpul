package auth

import (
	"fmt"

	"github.com/radityawisnucn/simpul/apps/api/internal/mail"
)

// resetMail builds the reset code mail in the user's locale ('id' or 'en').
func resetMail(locale, to, code string) mail.Message {
	if locale == "en" {
		return mail.Message{
			To:      to,
			Subject: "Your Simpul password reset code",
			Text: fmt.Sprintf("Your Simpul password reset code is %s. It is valid for 10 minutes.\n\n"+
				"If you did not ask to reset your password, ignore this email.", code),
		}
	}
	return mail.Message{
		To:      to,
		Subject: "Kode reset kata sandi Simpul",
		Text: fmt.Sprintf("Kode reset kata sandi Simpul kamu adalah %s. Kode ini berlaku 10 menit.\n\n"+
			"Jika kamu tidak meminta reset kata sandi, abaikan email ini.", code),
	}
}
