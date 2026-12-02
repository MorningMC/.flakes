import subprocess
import pyperclip
from rapidocr import RapidOCR


def main():
    # Read the image from stdin
    engine = RapidOCR()
    result = engine('/dev/stdin')

    # Concatenate the identified texts with newlines & copy to clipboard
    pyperclip.copy('\n'.join(result.txts))

    # Create Noctalia notification when finished. We do not use `os.exec*`
    # calls as replacing processes immediately after copying might prevent the
    # async clipboard backend from finalizing the write operation.
    subprocess.call([
        # Wrap the arguments to prevent exceeding line length limits (Python
        # has its separate value of 80)
        'noctalia',
        'msg',
        'notification-show',
        'OCR result copied to clipboard'
    ])


if __name__ == '__main__':
    main()
