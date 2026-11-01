using System;
using System.Data;
using System.Web;
using System.Web.UI;

namespace WebAppPoliMusicV3
{
    /// <summary>
    /// Helper used by the master page and by the pages to get the user
    /// that is logged in. The user is kept in Session (set by Login.aspx)
    /// and, if the session was lost, it is rebuilt from the forms ticket.
    /// </summary>
    public static class UserSession
    {
        public const string DefaultPhoto = "~/UserImages/default.jpg";

        public static EntityLayer.PoliMusicV3.User GetAuthenticatedUser(string strConnString)
        {
            HttpContext context = HttpContext.Current;
            if (context == null)
            {
                return null;
            }
            if (context.Session != null && context.Session[EntityLayer.PoliMusicV3.Util.Constants.USER] != null)
            {
                return context.Session[EntityLayer.PoliMusicV3.Util.Constants.USER] as EntityLayer.PoliMusicV3.User;
            }
            if (context.User == null || context.User.Identity == null || !context.User.Identity.IsAuthenticated)
            {
                return null;
            }

            string userName = context.User.Identity.Name;
            EntityLayer.PoliMusicV3.User user = null;
            try
            {
                DataTable dtUser = new BLL.PoliMusicV3.User(strConnString).Read();
                foreach (DataRow row in dtUser.Rows)
                {
                    if (string.Equals(row["USERNAME"].ToString(), userName, StringComparison.OrdinalIgnoreCase))
                    {
                        user = new EntityLayer.PoliMusicV3.User();
                        user.ID = Convert.ToInt32(row["ID_USER"]);
                        user.UserName = row["USERNAME"].ToString();
                        user.Email = row["EMAIL"].ToString();
                        user.Birthday = row["BIRTHDAY"].ToString();
                        user.Photo = row["USER_PHOTO"].ToString();
                        user.UserType = Convert.ToInt32(row["USER_TYPE"]);
                        break;
                    }
                }
            }
            catch (Exception)
            {
                user = null;
            }

            if (user == null)
            {
                user = new EntityLayer.PoliMusicV3.User();
                user.UserName = userName;
                user.Photo = DefaultPhoto;
            }
            if (context.Session != null)
            {
                context.Session[EntityLayer.PoliMusicV3.Util.Constants.USER] = user;
            }
            return user;
        }

        public static string GetDisplayName(EntityLayer.PoliMusicV3.User user)
        {
            if (user == null || string.IsNullOrEmpty(user.UserName))
            {
                return "Invitado";
            }
            return user.UserName;
        }

        /// <summary>
        /// Returns the URL of the user photo. If the file does not exist on
        /// the server the default avatar is used instead of a broken image.
        /// </summary>
        public static string GetPhotoUrl(Page page, EntityLayer.PoliMusicV3.User user)
        {
            string photo = (user != null && !string.IsNullOrEmpty(user.Photo)) ? user.Photo.Trim() : DefaultPhoto;
            try
            {
                if (!photo.StartsWith("~"))
                {
                    photo = "~/" + photo.TrimStart('/');
                }
                if (!System.IO.File.Exists(page.Server.MapPath(photo)))
                {
                    photo = DefaultPhoto;
                }
            }
            catch (Exception)
            {
                photo = DefaultPhoto;
            }
            return page.ResolveUrl(photo);
        }
    }
}
