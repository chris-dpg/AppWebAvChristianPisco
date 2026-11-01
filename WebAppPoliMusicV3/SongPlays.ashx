<%@ WebHandler Language="C#" Class="WebAppPoliMusicV3.SongPlays" %>

using System;
using System.Configuration;
using System.Web;

namespace WebAppPoliMusicV3
{
    /// <summary>
    /// Handler used by Song.aspx to increase the PLAYS counter of a song
    /// without reloading the page (and without stopping the audio).
    /// </summary>
    public class SongPlays : IHttpHandler
    {
        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json";
            context.Response.Cache.SetCacheability(HttpCacheability.NoCache);

            int idSong;
            if (context.Request.QueryString["id"] == null ||
                !int.TryParse(context.Request.QueryString["id"], out idSong) ||
                idSong <= 0)
            {
                context.Response.StatusCode = 400;
                context.Response.Write("{\"ok\":false,\"message\":\"invalid id\"}");
                return;
            }

            string strConnString = ConfigurationManager.ConnectionStrings["BDD_PoliMusicConnectionString"].ConnectionString;
            try
            {
                int rows = new BLL.PoliMusicV3.Song(strConnString).IncrementPlays(idSong);
                context.Response.Write("{\"ok\":" + (rows > 0 ? "true" : "false") + "}");
            }
            catch (Exception)
            {
                context.Response.StatusCode = 500;
                context.Response.Write("{\"ok\":false,\"message\":\"database error\"}");
            }
        }

        public bool IsReusable
        {
            get { return false; }
        }
    }
}
