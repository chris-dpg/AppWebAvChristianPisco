using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Web;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebAppPoliMusicV2
{
    public partial class Song : System.Web.UI.Page
    {
        private string strConnString = ConfigurationManager.ConnectionStrings["BDD_PoliMusicConnectionString"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Page.IsPostBack)
            {
                LoadAuthenticatedUser();
                LoadSongs();
            }
        }

        private void LoadAuthenticatedUser()
        {
            Entities.User user = GetAuthenticatedUser();
            string userName = (user != null && !string.IsNullOrEmpty(user.UserName)) ? user.UserName : "Usuario";
            string photo = (user != null && !string.IsNullOrEmpty(user.Photo)) ? user.Photo : "~/UserImages/default.jpg";

            lblUserName.Text = HttpUtility.HtmlEncode(userName);
            lblGreeting.Text = "Hola, " + HttpUtility.HtmlEncode(userName);
            imgUserPhoto.ImageUrl = ResolveUrl(photo);
            imgUserPhoto.AlternateText = userName;
        }

        private Entities.User GetAuthenticatedUser()
        {
            if (Session[Util.Constants.USER] != null)
            {
                return Session[Util.Constants.USER] as Entities.User;
            }
            if (Context.User == null || Context.User.Identity == null || !Context.User.Identity.IsAuthenticated)
            {
                return null;
            }

            string userName = Context.User.Identity.Name;
            DataTable dtUser = new BLL.User(strConnString).Read();
            foreach (DataRow row in dtUser.Rows)
            {
                if (string.Equals(row["USERNAME"].ToString(), userName, StringComparison.OrdinalIgnoreCase))
                {
                    Entities.User user = new Entities.User();
                    user.ID = Convert.ToInt32(row["ID_USER"]);
                    user.UserName = row["USERNAME"].ToString();
                    user.Email = row["EMAIL"].ToString();
                    user.Birthday = row["BIRTHDAY"].ToString();
                    user.Photo = row["USER_PHOTO"].ToString();
                    user.UserType = Convert.ToInt32(row["USER_TYPE"]);
                    Session[Util.Constants.USER] = user;
                    return user;
                }
            }

            Entities.User fallback = new Entities.User();
            fallback.UserName = userName;
            fallback.Photo = "~/UserImages/default.jpg";
            return fallback;
        }

        private void LoadSongs()
        {
            try
            {
                DataTable dtSong = new BLL.Song(strConnString).Read();
                List<Entities.Song> songs = new List<Entities.Song>();

                foreach (DataRow row in dtSong.Rows)
                {
                    Entities.Song song = new Entities.Song();
                    song.ID = Convert.ToInt32(row["ID_SONG"]);
                    song.SongName = row["SONG_NAME"].ToString();
                    song.SongPath = ResolveSongPath(row["SONG_PATH"].ToString());
                    song.Plays = (row["PLAYS"] == DBNull.Value) ? 0 : Convert.ToInt32(row["PLAYS"]);
                    songs.Add(song);
                }

                rptSongs.DataSource = songs;
                rptSongs.DataBind();
                rptLibrary.DataSource = songs;
                rptLibrary.DataBind();

                lblSongCount.Text = songs.Count.ToString();
                lblLibraryCount.Text = songs.Count.ToString();
                pnlEmpty.Visible = (songs.Count == 0);
                lblMessage.Visible = false;
            }
            catch (Exception ex)
            {
                lblMessage.Text = "No se pudo cargar la lista de canciones: " + HttpUtility.HtmlEncode(ex.Message);
                lblMessage.Visible = true;
                pnlEmpty.Visible = true;
            }
        }

        private string ResolveSongPath(string songPath)
        {
            if (string.IsNullOrEmpty(songPath))
            {
                return string.Empty;
            }
            songPath = songPath.Trim();
            if (songPath.StartsWith("~"))
            {
                return ResolveUrl(songPath);
            }
            if (songPath.StartsWith("/") || songPath.IndexOf("://") > -1)
            {
                return songPath;
            }
            return ResolveUrl("~/" + songPath);
        }
    }
}
