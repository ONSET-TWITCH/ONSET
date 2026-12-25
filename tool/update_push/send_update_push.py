import json
import os
import re
import sys
import urllib.error
import urllib.request

from google.auth.transport.requests import Request
from google.oauth2 import service_account

SCOPE = 'https://www.googleapis.com/auth/firebase.messaging'


def topic(repo):
    return 'updates-' + re.sub(r'[^A-Za-z0-9._~%-]', '_', repo)


def message(repo, build):
    return {
        'message': {
            'topic': topic(repo),
            'data': {'build': str(build)},
            'android': {'priority': 'high'},
        },
    }


def main(repo, build):
    info = json.loads(os.environ['FIREBASE_SERVICE_ACCOUNT'])
    credentials = service_account.Credentials.from_service_account_info(
        info, scopes=[SCOPE],
    )
    credentials.refresh(Request())
    request = urllib.request.Request(
        f"https://fcm.googleapis.com/v1/projects/{info['project_id']}/messages:send",
        data=json.dumps(message(repo, build)).encode(),
        headers={
            'Authorization': f'Bearer {credentials.token}',
            'Content-Type': 'application/json',
        },
    )
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            print(f'Update push sent to {topic(repo)}: HTTP {response.status}')
    except urllib.error.HTTPError as error:
        print(f'::warning::Update push failed: HTTP {error.code} {error.read().decode()}')
        sys.exit(1)


if __name__ == '__main__':
    main(sys.argv[1], int(sys.argv[2]))
