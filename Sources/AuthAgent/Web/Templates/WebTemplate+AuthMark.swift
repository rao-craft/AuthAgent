import Foundation

extension WebTemplate {
    static let authMark = #"""
//@if mark.image || mark.words
import styles from './auth.module.css';

//@endif

// The site's mark at the head of Sign In and Sign Up.
export function AuthMark() {
//@if mark.image
  return <img className={styles.markImage} src={ {{w:mark}} } alt="" />;
//@endif
//@if mark.words
  return <p className={styles.markWords}>{ {{w:mark}} }</p>;
//@endif
//@if !mark.image && !mark.words
  return null;
//@endif
}
"""#
}
